import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../floor_plan/domain/services/seat_labels.dart';
import '../../domain/entities/portal_entities.dart';
import '../bloc/event_bloc.dart';
import 'guest_dialogs.dart';
import 'portal_labels.dart';

/// The Guests tab (root docs/29 §6.4): add one, paste a list, edit, delete,
/// search by name or group. Changes are offered only while `can.guests`.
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
        final editable = detail.can.guests;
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
                  : ListView.separated(
                      itemCount: guests.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) => _GuestTile(
                        guest: guests[i],
                        seatLabel: guests[i].seatId == null ? null : index.labelOf(guests[i].seatId),
                        editable: editable && !state.busy,
                      ),
                    ),
            ),
          ],
        );
      },
    );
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

class _GuestTile extends StatelessWidget {
  final Guest guest;
  final String? seatLabel;
  final bool editable;

  const _GuestTile({required this.guest, required this.seatLabel, required this.editable});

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
