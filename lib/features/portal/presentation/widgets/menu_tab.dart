import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/services/menu_rules.dart';
import '../bloc/event_bloc.dart';
import '../bloc/menu_cubit.dart';
import 'dish_gallery.dart';
import 'menu_labels.dart';
import 'menu_totals.dart';

/// The Menu tab (root docs/30 §6): where the menu stands, the menus the
/// business offers, their courses and dishes, a children's menu when there
/// are children, the totals, and Save / Send.
class MenuTab extends StatelessWidget {
  final String businessName;

  const MenuTab({super.key, required this.businessName});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<MenuCubit, MenuState>(
      builder: (context, state) {
        final view = state.view;
        if (view == null) {
          if (state.loadFailure == null) return const Center(child: CircularProgressIndicator());
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(padding: const EdgeInsets.all(16), child: Text(failureText(l10n, state.loadFailure!))),
                TextButton(onPressed: () => context.read<MenuCubit>().load(), child: Text(l10n.commonRetry)),
              ],
            ),
          );
        }

        final cubit = context.read<MenuCubit>();
        final selection = state.selection;
        final editable = view.editable && !state.busy;
        final adult = view.menuById(selection.menuId);
        final child = view.menuById(selection.childMenuId);
        // Children among those who eat, or tagged on the guest list (who may
        // not have replied yet).
        final childOnList = context.select<EventBloc, bool>(
            (bloc) => bloc.state.detail?.guests.any((g) => g.tags.contains(GuestTags.child)) ?? false);
        final hasChildren = childOnList || view.guests.any((g) => g.child) || view.summary.children > 0;
        final offerChildren = view.childMenus.isNotEmpty && (hasChildren || selection.childMenuId != null);

        return ListView(
          key: const Key('menu.list'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _MenuStatus(view: view, businessName: businessName),
            const SizedBox(height: 16),
            if (view.adultMenus.isEmpty)
              Text(l10n.menuNoneOffered)
            else ...[
              Text(l10n.menuChooseTitle, style: Theme.of(context).textTheme.titleLarge),
              if (state.check.menuMissing)
                _Problem(adult != null && !adult.active ? l10n.menuChosenRetired : l10n.menuMissing),
              const SizedBox(height: 8),
              for (final menu in view.adultMenus)
                _MenuCard(
                  menu: menu,
                  currency: view.currency,
                  chosen: menu.id == selection.menuId,
                  onTap: editable && menu.active ? () => cubit.chooseMenu(menu.id) : null,
                ),
            ],
            if (adult != null)
              _Courses(
                menu: adult,
                selection: selection,
                check: state.check,
                editable: editable,
                currency: view.currency,
              ),
            if (offerChildren) ...[
              const SizedBox(height: 24),
              Text(l10n.menuChildrenTitle, style: Theme.of(context).textTheme.titleLarge),
              Text(l10n.menuChildrenHint, style: Theme.of(context).textTheme.bodySmall),
              if (state.check.childMenuInvalid) _Problem(l10n.menuChildInvalid),
              const SizedBox(height: 8),
              _NoChildMenuCard(
                chosen: selection.childMenuId == null,
                onTap: editable ? () => cubit.chooseMenu(null, child: true) : null,
              ),
              for (final menu in view.childMenus)
                _MenuCard(
                  menu: menu,
                  currency: view.currency,
                  chosen: menu.id == selection.childMenuId,
                  onTap: editable && menu.active ? () => cubit.chooseMenu(menu.id, child: true) : null,
                ),
              if (child != null && child.forChildren)
                _Courses(
                  menu: child,
                  selection: selection,
                  check: state.check,
                  editable: editable,
                  currency: view.currency,
                ),
            ],
            const SizedBox(height: 24),
            MenuTotals(view: view, stale: state.dirty),
          ],
        );
      },
    );
  }
}

/// Where the menu stands, until when it can change, and why it cannot.
class _MenuStatus extends StatelessWidget {
  final EventMenu view;
  final String businessName;

  const _MenuStatus({required this.view, required this.businessName});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final approved = view.state == MenuStates.approved;
    final deadlinePassed = view.locked && !approved;

    final String explanation;
    if (approved) {
      explanation = l10n.menuApproved(businessName);
    } else if (deadlinePassed) {
      explanation = l10n.menuDeadlinePassed(businessName);
    } else if (!view.editable) {
      explanation = l10n.menuReadOnly;
    } else if (view.state == MenuStates.submitted) {
      explanation = l10n.menuWaiting(businessName);
    } else {
      explanation = l10n.menuIntro(businessName);
    }

    String? deadline;
    final closesAt = view.closesAt;
    if (closesAt != null && !approved) {
      final date = closesAtLabel(context, closesAt);
      if (deadlinePassed) {
        deadline = l10n.menuClosedOn(date);
      } else if (view.editable) {
        deadline = l10n.menuChangeUntil(date);
      }
    }

    return Card(
      key: const Key('menu.status'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  key: Key('menu.state.${view.state}'),
                  avatar: Icon(menuStateIcon(view.state), size: 18),
                  label: Text(menuStateLabel(l10n, view.state)),
                  visualDensity: VisualDensity.compact,
                ),
                if (view.locked || !view.editable) const Icon(Icons.lock_outline, size: 18),
                if (deadline != null)
                  Text(deadline, key: const Key('menu.deadline'), style: theme.textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(explanation, key: const Key('menu.explanation')),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final PortalMenu menu;
  final String? currency;
  final bool chosen;
  final VoidCallback? onTap;

  const _MenuCard({required this.menu, required this.currency, required this.chosen, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final price = hasPrice(menu.pricePerPerson) ? formatMoney(context, menu.pricePerPerson, currency) : null;
    final description = menu.description?.trim() ?? '';

    return Card(
      key: Key('menu.card.${menu.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: chosen ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
          width: chosen ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (menu.photoUrl != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  menu.photoUrl!,
                  fit: BoxFit.cover,
                  semanticLabel: menu.name,
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(child: Icon(Icons.restaurant_menu, size: 40)),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(menu.name, style: theme.textTheme.titleMedium)),
                      if (!menu.active) const _Retired(),
                      if (chosen) ...[
                        Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 20),
                        const SizedBox(width: 4),
                        Text(l10n.menuChosen, style: TextStyle(color: theme.colorScheme.primary)),
                      ],
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(description, maxLines: chosen ? null : 3, overflow: chosen ? null : TextOverflow.ellipsis),
                  ],
                  if (price != null) ...[
                    const SizedBox(height: 8),
                    Text(l10n.menuPricePerPerson(price), style: theme.textTheme.titleSmall),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoChildMenuCard extends StatelessWidget {
  final bool chosen;
  final VoidCallback? onTap;

  const _NoChildMenuCard({required this.chosen, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: const Key('menu.child.none'),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: chosen ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
          width: chosen ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          chosen ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: chosen ? theme.colorScheme.primary : null,
        ),
        title: Text(l10n.menuNoChildMenu),
        subtitle: Text(l10n.menuNoChildMenuHint),
      ),
    );
  }
}

/// The courses of a chosen menu, each with its rule and its dishes.
class _Courses extends StatelessWidget {
  final PortalMenu menu;
  final MenuSelection selection;
  final MenuCheck check;
  final bool editable;
  final String? currency;

  const _Courses({
    required this.menu,
    required this.selection,
    required this.check,
    required this.editable,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.read<MenuCubit>();
    return Column(
      key: Key('menu.courses.${menu.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A retired course or dish is listed only while it is still picked,
        // so the person sees what to replace.
        for (final group in menu.groups)
          if (group.active || selection.picked(group.id).isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(group.name, style: theme.textTheme.titleMedium),
            if (!group.active) const _Retired(),
            Text(chooseRule(l10n, group), key: Key('menu.rule.${group.id}'), style: theme.textTheme.labelLarge),
            if (group.maxChoices > 1)
              Text(group.perGuest ? l10n.menuPerGuestHint : l10n.menuServedToAll, style: theme.textTheme.bodySmall),
            if (check.groups[group.id] case final GroupProblem problem)
              _Problem(groupProblemText(l10n, group, problem), key: Key('menu.problem.${group.id}')),
            for (final option in group.options)
              if (option.active || selection.picked(group.id).contains(option.id))
                _OptionTile(
                  option: option,
                  single: group.maxChoices <= 1,
                  picked: selection.picked(group.id).contains(option.id),
                  currency: currency,
                  onTap: editable &&
                          (selection.picked(group.id).contains(option.id) || MenuRules.canPickMore(selection, group))
                      ? () => cubit.toggleOption(group, option.id)
                      : null,
                ),
          ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final MenuOption option;
  final bool single;
  final bool picked;
  final String? currency;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.option,
    required this.single,
    required this.picked,
    required this.currency,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final extra = hasPrice(option.extraPrice) ? formatMoney(context, option.extraPrice, currency) : null;
    final description = option.description?.trim() ?? '';
    final Widget mark = single
        ? Icon(
            picked ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: picked ? theme.colorScheme.primary : (onTap == null ? theme.disabledColor : null),
          )
        : Checkbox(value: picked, onChanged: onTap == null ? null : (_) => onTap!());

    return ListTile(
      key: Key('menu.option.${option.id}'),
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      enabled: onTap != null || picked,
      leading: mark,
      // The first photo, small; tapping it opens them all (not the pick).
      trailing: option.photos.isEmpty ? null : DishThumbnail(dish: option),
      title: option.active ? Text(option.name) : Row(children: [Flexible(child: Text(option.name)), const _Retired()]),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (description.isNotEmpty) Text(description),
          if (extra != null) Text(l10n.menuExtraPrice(extra), style: theme.textTheme.labelMedium),
          if (option.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final tag in option.tags)
                    Chip(
                      avatar: Icon(dishTagIcon(tag), size: 16),
                      label: Text(dishTagLabel(l10n, tag)),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                ],
              ),
            ),
          if (option.allergens.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.menuContains(option.allergens.map((a) => allergenLabel(l10n, a)).join(', ')),
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// "No longer offered", beside something the business retired.
class _Retired extends StatelessWidget {
  const _Retired();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        context.l10n.menuRetired,
        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error, fontStyle: FontStyle.italic),
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  final String text;

  const _Problem(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 16, color: color),
          const SizedBox(width: 4),
          Expanded(child: Text(text, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}

/// Save the draft, or send it; what is unsaved can be dropped. The event
/// screen shows it under the Menu tab, as the screen's bottom bar, so a
/// message about the last save never covers the next button.
class MenuActionsBar extends StatelessWidget {
  final String businessName;

  const MenuActionsBar({super.key, required this.businessName});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MenuCubit, MenuState>(
      builder: (context, state) {
        if (!(state.view?.editable ?? false)) return const SizedBox.shrink();
        return _actions(context, state);
      },
    );
  }

  Widget _actions(BuildContext context, MenuState state) {
    final l10n = context.l10n;
    final cubit = context.read<MenuCubit>();
    final view = state.view!;
    // A sent menu with nothing changed has nothing new to send.
    final canSend = !state.busy && (state.dirty || view.state == MenuStates.draft);
    return Material(
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.dirty)
                Row(
                  children: [
                    Icon(Icons.circle, size: 10, color: Theme.of(context).colorScheme.tertiary),
                    const SizedBox(width: 6),
                    Expanded(child: Text(l10n.menuUnsaved, key: const Key('menu.unsaved'))),
                    TextButton(
                      key: const Key('menu.discard'),
                      onPressed: state.busy ? null : cubit.discard,
                      child: Text(l10n.menuDiscard),
                    ),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('menu.save'),
                      onPressed: state.dirty && !state.busy ? cubit.save : null,
                      child: Text(l10n.menuSaveDraft, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const Key('menu.submit'),
                      onPressed: canSend ? cubit.submit : null,
                      child: Text(l10n.menuSendTo(businessName), overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
