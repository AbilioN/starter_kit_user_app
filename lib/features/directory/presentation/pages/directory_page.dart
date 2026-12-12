import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../bloc/directory_bloc.dart';
import '../widgets/business_tile.dart';

/// The directory (root docs/29 §6.2): public, so it is also reachable signed
/// out from the entry screen ([standalone] then gives it its own app bar).
class DirectoryPage extends StatelessWidget {
  final bool standalone;

  const DirectoryPage({super.key, this.standalone = false});

  @override
  Widget build(BuildContext context) {
    final view = BlocProvider(
      create: (_) => getIt<DirectoryBloc>()..add(const DirectoryStarted()),
      child: const DirectoryView(),
    );
    if (!standalone) return view;
    return Scaffold(appBar: AppBar(title: Text(context.l10n.directoryTitle)), body: view);
  }
}

class DirectoryView extends StatefulWidget {
  const DirectoryView({super.key});

  @override
  State<DirectoryView> createState() => _DirectoryViewState();
}

class _DirectoryViewState extends State<DirectoryView> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        context.read<DirectoryBloc>().add(const DirectoryMoreRequested());
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onQuery(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) context.read<DirectoryBloc>().add(DirectoryQueryChanged(text));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<DirectoryBloc, DirectoryState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _search,
                onChanged: _onQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.directorySearch,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final kind in <String?>[null, ...businessKinds])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(kind == null ? l10n.directoryAllKinds : kindLabel(l10n, kind)),
                        selected: state.kind == kind,
                        onSelected: (_) => context.read<DirectoryBloc>().add(DirectoryKindChanged(kind)),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _results(context, state)),
          ],
        );
      },
    );
  }

  Widget _results(BuildContext context, DirectoryState state) {
    final l10n = context.l10n;
    if (state.loading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.failure != null && state.items.isEmpty) {
      return _Message(
        text: failureText(l10n, state.failure!),
        action: TextButton(
          onPressed: () => context.read<DirectoryBloc>().add(const DirectoryStarted()),
          child: Text(l10n.commonRetry),
        ),
      );
    }
    if (state.items.isEmpty) return _Message(text: l10n.directoryEmpty);

    return RefreshIndicator(
      onRefresh: () async => context.read<DirectoryBloc>().add(const DirectoryStarted()),
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.items.length + (state.loadingMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= state.items.length) {
            return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
          }
          final business = state.items[i];
          return BusinessTile(
            business: business,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => AppRouter.openBusiness(context, business.tenant, known: business),
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Message({required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text(text, textAlign: TextAlign.center), if (action != null) action!],
        ),
      ),
    );
  }
}
