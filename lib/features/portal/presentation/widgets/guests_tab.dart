import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../floor_plan/domain/services/seat_labels.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/entities/portal_entities.dart';
import '../bloc/event_bloc.dart';
import '../bloc/menu_cubit.dart';
import 'dish_dialog.dart';
import 'guest_dialogs.dart';
import 'portal_labels.dart';

/// The Guests tab (root docs/29 §6.4): add one, paste a list, edit, delete,
/// search by name or group. Changes are offered only while the guests
/// module is editable.
///
/// With the menu on and a per-guest course offering more than one dish
/// (root docs/30 §6), each guest also shows their dish, marked when it is
/// only the suggestion, and it can be changed.
class GuestsTab extends StatefulWidget {
  const GuestsTab({super.key});

  @override
  State<GuestsTab> createState() => _GuestsTabState();
}

class _GuestsTabState extends State<GuestsTab> with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        final detail = state.detail;
        if (detail == null) return const SizedBox.shrink();
        final editable = detail.canEdit(PortalModuleTypes.guests);
        final index = SeatIndex.of(detail.plan?.document);
        final guests = _matching(detail.guests);
        final seated = detail.guests.where((g) => g.seatId != null).length;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                key: const Key('guests.search'),
                controller: _search,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: l10n.guestsSearch,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.guestsCounter(detail.guests.length, seated))),
                  if (editable) ...[
                    TextButton.icon(
                      key: const Key('guests.paste'),
                      onPressed: state.busy ? null : () => _paste(context),
                      icon: const Icon(Icons.playlist_add),
                      label: Text(l10n.guestsPaste),
                    ),
                    FilledButton.tonalIcon(
                      key: const Key('guests.add'),
                      onPressed: state.busy ? null : () => _add(context),
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: Text(l10n.guestsAdd),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: guests.isEmpty
                  ? Center(child: Text(detail.guests.isEmpty ? l10n.guestsNone : l10n.guestsNoMatch))
                  : _withMenu(
                      on: detail.module(PortalModuleTypes.menu) != null,
                      builder: (menu) => ListView.separated(
                        itemCount: guests.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) => _GuestTile(
                          guest: guests[i],
                          seatLabel: guests[i].seatId == null ? null : index.labelOf(guests[i].seatId),
                          editable: editable && !state.busy,
                          dishes: menu == null ? const [] : dishesOf(menu.view, guests[i].id),
                          dishesEditable: menu != null && menu.editable && !menu.busy,
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  /// The list, reading the menu too when the menu module is on (and only
  /// then: without it there is no MenuCubit to read).
  Widget _withMenu({required bool on, required Widget Function(MenuState? menu) builder}) {
    if (!on) return builder(null);
    return BlocBuilder<MenuCubit, MenuState>(builder: (context, menu) => builder(menu));
  }

  List<Guest> _matching(List<Guest> guests) {
    if (_query.isEmpty) return guests;
    return guests
        .where((g) => g.name.toLowerCase().contains(_query) || (g.groupLabel ?? '').toLowerCase().contains(_query))
        .toList();
  }

  Future<void> _add(BuildContext context) async {
    final bloc = context.read<EventBloc>();
    final draft = await showGuestForm(context);
    if (draft != null) bloc.add(GuestsAddRequested([draft]));
  }

  Future<void> _paste(BuildContext context) async {
    final bloc = context.read<EventBloc>();
    final drafts = await showPasteGuests(context);
    if (drafts != null && drafts.isNotEmpty) bloc.add(GuestsAddRequested(drafts));
  }
}

/// A guest's dish in one per-guest course.
class DishLine {
  final MenuGroup group;
  final MenuOption? option;
  final bool suggested;

  const DishLine({required this.group, required this.option, required this.suggested});
}

/// [guestId]'s dishes: one per per-guest course of their menu where more than
/// one dish was picked. None when the guest does not eat (said no) or there
/// is nothing to choose.
List<DishLine> dishesOf(EventMenu? view, String guestId) {
  if (view == null) return const [];
  final guest = view.guestById(guestId);
  if (guest == null) return const [];
  return [
    for (final group in view.dishGroups(guest.menuId))
      if (guest.dishes[group.id] case final GuestDish dish)
        DishLine(group: group, option: group.optionById(dish.optionId), suggested: dish.suggested),
  ];
}

class _GuestTile extends StatelessWidget {
  final Guest guest;
  final String? seatLabel;
  final bool editable;
  final List<DishLine> dishes;
  final bool dishesEditable;

  const _GuestTile({
    required this.guest,
    required this.seatLabel,
    required this.editable,
    this.dishes = const [],
    this.dishesEditable = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final details = [
      if ((guest.groupLabel ?? '').isNotEmpty) guest.groupLabel!,
      seatLabel == null ? l10n.seatNotSeated : l10n.seatLabel(seatLabel!),
      rsvpLabel(l10n, guest.rsvp),
    ].join(' · ');

    return ListTile(
      title: Row(
        children: [
          Flexible(child: Text(guest.name, overflow: TextOverflow.ellipsis)),
          for (final tag in guest.tags)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Tooltip(message: tagLabel(l10n, tag), child: Icon(tagIcon(tag), size: 16)),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details),
          if ((guest.allergyNote ?? '').isNotEmpty)
            Text(guest.allergyNote!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          for (final dish in dishes) _DishRow(guest: guest, dish: dish, editable: dishesEditable),
        ],
      ),
      onTap: editable ? () => _edit(context) : null,
      trailing: editable
          ? PopupMenuButton<String>(
              key: Key('guest.menu.${guest.id}'),
              onSelected: (action) => action == 'edit' ? _edit(context) : _remove(context),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
                PopupMenuItem(value: 'delete', child: Text(l10n.commonDelete)),
              ],
            )
          : null,
    );
  }

  Future<void> _edit(BuildContext context) async {
    final bloc = context.read<EventBloc>();
    final draft = await showGuestForm(context, guest: guest);
    if (draft != null) bloc.add(GuestUpdateRequested(guest.id, draft));
  }

  Future<void> _remove(BuildContext context) async {
    final bloc = context.read<EventBloc>();
    if (await confirmRemoveGuest(context, guest)) bloc.add(GuestDeleteRequested(guest.id));
  }
}

class _DishRow extends StatelessWidget {
  final Guest guest;
  final DishLine dish;
  final bool editable;

  const _DishRow({required this.guest, required this.dish, required this.editable});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return InkWell(
      key: Key('guest.dish.${guest.id}.${dish.group.id}'),
      onTap: editable ? () => _choose(context) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            const Icon(Icons.restaurant, size: 14),
            const SizedBox(width: 4),
            Flexible(child: Text(l10n.dishLine(dish.group.name, dish.option?.name ?? '—'))),
            if (dish.suggested) ...[
              const SizedBox(width: 6),
              Text(
                l10n.dishSuggested,
                key: Key('guest.dish.suggested.${guest.id}.${dish.group.id}'),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.tertiary,
                ),
              ),
            ],
            if (editable) ...[const SizedBox(width: 4), const Icon(Icons.edit_outlined, size: 14)],
          ],
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final cubit = context.read<MenuCubit>();
    final view = cubit.state.view;
    if (view == null) return;
    final picked = [
      for (final id in view.selection.picked(dish.group.id))
        if (dish.group.optionById(id) case final MenuOption option)
          if (option.active) option,
    ];
    final choice = await showDishChoice(
      context,
      guestName: guest.name,
      group: dish.group,
      options: picked,
      current: dish.suggested ? null : dish.option?.id,
    );
    if (choice != null) await cubit.chooseDish(guest.id, dish.group.id, choice.optionId);
  }
}
