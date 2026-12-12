import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../../../directory/presentation/widgets/business_tile.dart';
import '../../domain/entities/business_link.dart';
import '../bloc/my_businesses_cubit.dart';

String levelLabel(AppLocalizations l10n, LinkLevel level) => switch (level) {
      LinkLevel.interested => l10n.levelInterested,
      LinkLevel.client => l10n.levelClient,
      LinkLevel.ended => l10n.levelEnded,
      LinkLevel.unknown => l10n.levelUnknown,
    };

/// The person's businesses with their level (root docs/29 §6.3): a business
/// opens at `client`, and at `interested` when the platform gives it a
/// portal (a prospect's proposals, root docs/32 §5.1); `interested` reads
/// "Request sent".
///
/// Expects a [MyBusinessesCubit] above it (the hub provides one, so the tab
/// keeps its list while the person moves between tabs).
class MyBusinessesPage extends StatelessWidget {
  const MyBusinessesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<MyBusinessesCubit, MyBusinessesState>(
      builder: (context, state) {
        final cubit = context.read<MyBusinessesCubit>();
        Widget body;
        if (state.loading && state.links.isEmpty) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.failure != null && state.links.isEmpty) {
          body = _centered(
            Text(failureText(l10n, state.failure!), textAlign: TextAlign.center),
            TextButton(onPressed: cubit.load, child: Text(l10n.commonRetry)),
          );
        } else if (state.links.isEmpty) {
          body = _centered(
            Text(l10n.myBusinessesEmpty, textAlign: TextAlign.center),
            FilledButton.tonalIcon(
              onPressed: () => AppRouter.openInvitation(context),
              icon: const Icon(Icons.mark_email_read_outlined),
              label: Text(l10n.signInInvitation),
            ),
          );
        } else {
          body = ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.links.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) => _LinkTile(link: state.links[i]),
          );
        }
        return RefreshIndicator(onRefresh: cubit.load, child: body);
      },
    );
  }

  Widget _centered(Widget text, Widget action) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [text, const SizedBox(height: 12), action]),
              ),
            ),
          ),
        ),
      );
}

class _LinkTile extends StatelessWidget {
  final BusinessLink link;

  const _LinkTile({required this.link});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final chipColor = switch (link.level) {
      LinkLevel.client => scheme.primaryContainer,
      LinkLevel.ended => scheme.errorContainer,
      _ => scheme.surfaceContainerHighest,
    };
    return BusinessTile(
      key: Key('business.${link.tenant}'),
      business: link.business,
      // A prospect is told what they will find inside (root docs/32 §5.1).
      note: link.level == LinkLevel.interested && link.opens ? l10n.levelProspect(link.business.name) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(
            label: Text(levelLabel(l10n, link.level)),
            backgroundColor: chipColor,
            visualDensity: VisualDensity.compact,
          ),
          if (link.opens) const Icon(Icons.chevron_right),
        ],
      ),
      onTap: link.opens
          ? () async {
              await AppRouter.openBusinessPortal(context, link);
              // A proposal accepted inside may have made the person a client.
              if (context.mounted) context.read<MyBusinessesCubit>().load();
            }
          : () => AppRouter.openBusiness(context, link.tenant, known: link.business),
    );
  }
}
