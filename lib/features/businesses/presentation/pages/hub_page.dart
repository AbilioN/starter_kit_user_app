import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../directory/presentation/pages/directory_page.dart';
import '../../domain/entities/business_link.dart';
import '../bloc/my_businesses_cubit.dart';
import '../bloc/pending_invitation.dart';
import 'my_businesses_page.dart';

/// Home for a signed-in platform account: the directory, the person's
/// businesses and their account. Opens on "My businesses", where a client's
/// business is one tap away.
class HubPage extends StatefulWidget {
  const HubPage({super.key});

  @override
  State<HubPage> createState() => _HubPageState();
}

class _HubPageState extends State<HubPage> {
  int _tab = 1;
  late final MyBusinessesCubit _businesses = getIt<MyBusinessesCubit>()..load();

  @override
  void initState() {
    super.initState();
    // An invitation opened before signing in is shown again now, for the
    // person to accept it as who they are.
    final pending = getIt<PendingInvitation>().take();
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openInvitation(pending));
    }
  }

  @override
  void dispose() {
    _businesses.close();
    super.dispose();
  }

  Future<void> _openInvitation([String? token]) async {
    final link = await AppRouter.openInvitation(context, token: token);
    if (!mounted || link is! BusinessLink) return;
    setState(() => _tab = 1);
    await _businesses.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = [l10n.directoryTitle, l10n.myBusinessesTitle, l10n.accountTitle];
    return BlocProvider.value(
      value: _businesses,
      child: Scaffold(
        appBar: AppBar(
          title: Text(titles[_tab]),
          actions: [
            if (_tab == 1)
              IconButton(
                tooltip: l10n.signInInvitation,
                icon: const Icon(Icons.mark_email_read_outlined),
                onPressed: _openInvitation,
              ),
          ],
        ),
        body: IndexedStack(
          index: _tab,
          children: const [DirectoryPage(), MyBusinessesPage(), AccountPage()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) {
            setState(() => _tab = i);
            if (i == 1) _businesses.load();
          },
          destinations: [
            NavigationDestination(icon: const Icon(Icons.storefront_outlined), label: l10n.navDirectory),
            NavigationDestination(icon: const Icon(Icons.handshake_outlined), label: l10n.navMyBusinesses),
            NavigationDestination(icon: const Icon(Icons.person_outline), label: l10n.navAccount),
          ],
        ),
      ),
    );
  }
}
