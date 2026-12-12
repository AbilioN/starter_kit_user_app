import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/locale/locale_controller.dart';
import '../bloc/session_bloc.dart';
import 'account_form_fields.dart';

/// Picks the app's language. It switches at once; signed in, it is also
/// saved as the account's own `locale`, which the app follows from then on
/// (if saving fails, the app goes back to the account's language).
///
/// Every call to a business's portal carries this language in
/// `Accept-Language` (root docs/31 §2.3), and the portal screens read what
/// they show again when it changes.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      key: const Key('language.menu'),
      icon: const Icon(Icons.translate),
      tooltip: context.l10n.accountLanguage,
      onSelected: (code) {
        getIt<LocaleController>().set(code);
        final session = context.read<SessionBloc>();
        if (session.state.isSignedIn) session.add(SessionLocaleChangeRequested(code));
      },
      itemBuilder: (_) => [
        for (final entry in languageNames.entries)
          PopupMenuItem(value: entry.key, key: Key('language.${entry.key}'), child: Text(entry.value)),
      ],
    );
  }
}
