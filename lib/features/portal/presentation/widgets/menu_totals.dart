import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/menu_entities.dart';
import 'menu_labels.dart';

/// Who eats, how many plates of each dish, and the estimated total (root
/// docs/30 §4.5), as the server counted them for the SAVED menu.
class MenuTotals extends StatelessWidget {
  final EventMenu view;

  /// The person has unsaved changes the totals do not reflect yet.
  final bool stale;

  const MenuTotals({super.key, required this.view, this.stale = false});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = view.summary;
    final total = formatMoney(context, summary.estimatedTotal, view.currency);

    // Plates grouped by menu, in the order the menus are offered.
    final byMenu = <String?, List<MenuPlate>>{};
    for (final plate in summary.plates) {
      byMenu.putIfAbsent(plate.menuId, () => []).add(plate);
    }
    final menuOrder = [
      for (final menu in view.menus)
        if (byMenu.containsKey(menu.id)) menu.id,
      for (final id in byMenu.keys)
        if (view.menuById(id) == null) id,
    ];

    return Card(
      key: const Key('menu.totals'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.menuTotalsTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${l10n.menuAdultsCount(summary.adults)} · ${l10n.menuChildrenCount(summary.children)}',
              key: const Key('menu.totals.people'),
            ),
            Text(l10n.menuTotalsWho, style: theme.textTheme.bodySmall),
            if (stale)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.menuTotalsAfterSave,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.tertiary)),
              ),
            if (summary.plates.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.menuPlates, style: theme.textTheme.titleSmall),
              for (final menuId in menuOrder) ...[
                if (view.menuById(menuId) case final PortalMenu menu)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(menu.name, style: theme.textTheme.labelLarge),
                  ),
                for (final plate in byMenu[menuId]!)
                  _PlateRow(
                    course: view.menuById(menuId)?.groupById(plate.groupId)?.name,
                    plate: plate,
                  ),
              ],
            ],
            if (total != null) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(child: Text(l10n.menuEstimatedTotal, style: theme.textTheme.titleSmall)),
                  Text(total, key: const Key('menu.totals.estimate'), style: theme.textTheme.titleMedium),
                ],
              ),
              Text(l10n.menuEstimateNote, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlateRow extends StatelessWidget {
  final String? course;
  final MenuPlate plate;

  const _PlateRow({required this.course, required this.plate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: Key('menu.plate.${plate.optionId}'),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(TextSpan(children: [
              if (course != null) TextSpan(text: '$course · ', style: theme.textTheme.bodySmall),
              TextSpan(text: plate.name),
            ])),
          ),
          Text('× ${plate.count}'),
        ],
      ),
    );
  }
}
