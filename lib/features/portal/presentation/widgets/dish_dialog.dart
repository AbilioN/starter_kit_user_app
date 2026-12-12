import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/menu_entities.dart';
import 'menu_labels.dart';

/// What the person picked for a guest: a dish, or [optionId] null to go
/// back to the suggestion.
class DishChoice {
  final String? optionId;

  const DishChoice(this.optionId);
}

/// One guest's dish in one course: the dishes picked for it, or the
/// suggestion. Answers null when dismissed.
Future<DishChoice?> showDishChoice(
  BuildContext context, {
  required String guestName,
  required MenuGroup group,
  required List<MenuOption> options,
  String? current,
}) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  Widget mark(bool on) => Icon(on ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      color: on ? theme.colorScheme.primary : null);

  return showDialog<DishChoice>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      key: const Key('dish.dialog'),
      title: Text(l10n.dishChooseTitle(guestName)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(group.name, style: theme.textTheme.labelLarge),
        ),
        ListTile(
          key: const Key('dish.suggestion'),
          leading: mark(current == null),
          title: Text(l10n.dishUseSuggestion),
          subtitle: Text(l10n.dishUseSuggestionHint),
          onTap: () => Navigator.of(dialogContext).pop(const DishChoice(null)),
        ),
        for (final option in options)
          ListTile(
            key: Key('dish.option.${option.id}'),
            leading: mark(current == option.id),
            title: Text(option.name),
            subtitle: option.tags.isEmpty ? null : Text(option.tags.map((t) => dishTagLabel(l10n, t)).join(' · ')),
            onTap: () => Navigator.of(dialogContext).pop(DishChoice(option.id)),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonCancel)),
          ),
        ),
      ],
    ),
  );
}
