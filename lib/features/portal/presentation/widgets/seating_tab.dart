import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../floor_plan/domain/services/plan_geometry.dart';
import '../../../floor_plan/domain/services/seat_labels.dart';
import '../../../floor_plan/presentation/widgets/plan_painter.dart';
import '../../../floor_plan/presentation/widgets/plan_view.dart';
import '../../domain/entities/portal_entities.dart';
import '../bloc/event_bloc.dart';

/// The Seating tab (root docs/29 §6.4): the saved plan with each seat free,
/// one of this person's guests, or taken (a ticket, another booking); tap a
/// seat to put a guest on it or empty it, or seat a guest by typing a label.
class SeatingTab extends StatefulWidget {
  const SeatingTab({super.key});

  @override
  State<SeatingTab> createState() => _SeatingTabState();
}

class _SeatingTabState extends State<SeatingTab> with AutomaticKeepAliveClientMixin {
  final _view = PlanViewController();
  String? _highlighted;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _view.dispose();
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
        final plan = detail.plan;
        if (plan == null) return Center(child: Text(l10n.eventNoPlan));

        final states = seatVisuals(detail, highlighted: _highlighted);
        final editable = detail.canEdit(PortalModuleTypes.seating) && !state.busy;

        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            final planView = Column(
              children: [
                Expanded(
                  child: PlanView(
                    structure: detail.structure?.document,
                    plan: plan.document,
                    controller: _view,
                    seatStates: states,
                    showSeatLabels: true,
                    onTap: (tap) => _tapSeat(context, detail, tap),
                  ),
                ),
                _Legend(hint: detail.canEdit(PortalModuleTypes.seating) ? l10n.seatingHint : null),
              ],
            );
            final list = _GuestSeats(detail: detail, editable: editable, onHighlight: _highlight);
            if (wide) {
              return Row(
                children: [
                  Expanded(flex: 3, child: planView),
                  const VerticalDivider(width: 1),
                  SizedBox(width: 360, child: list),
                ],
              );
            }
            return Column(
              children: [
                Expanded(flex: 3, child: planView),
                const Divider(height: 1),
                Expanded(flex: 2, child: list),
              ],
            );
          },
        );
      },
    );
  }

  void _highlight(String? seatId) => setState(() => _highlighted = seatId);

  Future<void> _tapSeat(BuildContext context, EventDetail detail, PlanTap tap) async {
    final plan = detail.plan;
    if (plan == null) return;
    final hit = PlanGeometry.seatAt(plan.document, tap.point, radius: tap.touchRadius);
    if (hit == null) return;
    final seatId = hit.seat.id;
    setState(() => _highlighted = seatId);
    await showSeatSheet(context, detail, seatId);
    if (mounted) setState(() => _highlighted = null);
  }
}

/// Every seat's colour: free, one of this person's guests, or taken by
/// someone the portal does not name.
Map<String, SeatVisual> seatVisuals(EventDetail detail, {String? highlighted}) {
  final states = <String, SeatVisual>{};
  for (final entry in detail.seats.entries) {
    final occupant = entry.value;
    if (occupant.taken) {
      states[entry.key] = SeatVisual.taken;
    } else if (occupant.guestId != null) {
      states[entry.key] = SeatVisual.mine;
    }
  }
  // A guest's own seat_id also marks the seat, whichever map the server filled.
  for (final guest in detail.guests) {
    final seat = guest.seatId;
    if (seat != null && states[seat] != SeatVisual.taken) states[seat] = SeatVisual.mine;
  }
  if (highlighted != null) states[highlighted] = SeatVisual.highlighted;
  return states;
}

/// The bottom sheet for one seat: who is on it, and who could be.
Future<void> showSeatSheet(BuildContext context, EventDetail detail, String seatId) {
  final bloc = context.read<EventBloc>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => BlocProvider.value(
      value: bloc,
      child: _SeatSheet(detail: detail, seatId: seatId),
    ),
  );
}

class _SeatSheet extends StatelessWidget {
  final EventDetail detail;
  final String seatId;

  const _SeatSheet({required this.detail, required this.seatId});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final index = SeatIndex.of(detail.plan?.document);
    final occupant = detail.seats[seatId];
    final current = detail.guests.where((g) => g.seatId == seatId).firstOrNull ??
        (occupant?.guestId == null ? null : detail.guestById(occupant!.guestId));
    final taken = occupant?.taken == true && current == null;
    final editable = detail.canEdit(PortalModuleTypes.seating);

    final children = <Widget>[
      ListTile(
        title: Text(l10n.seatLabel(index.labelOf(seatId)), style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          taken ? l10n.seatTaken : (current == null ? l10n.seatFree : l10n.seatSeated),
        ),
      ),
    ];

    if (taken) {
      children.add(Padding(padding: const EdgeInsets.all(16), child: Text(l10n.seatTakenBody)));
    } else {
      if (current != null) {
        children.add(ListTile(
          leading: const Icon(Icons.person),
          title: Text(current.name),
          subtitle: (current.groupLabel ?? '').isEmpty ? null : Text(current.groupLabel!),
          trailing: editable
              ? TextButton(
                  key: const Key('seat.empty'),
                  onPressed: () {
                    context.read<EventBloc>().add(SeatAssignRequested(seatId, null));
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.seatEmpty),
                )
              : null,
        ));
      }
      if (editable) {
        // Unseated guests first: they are who a free seat is usually for.
        final candidates = [
          ...detail.guests.where((g) => g.seatId == null),
          ...detail.guests.where((g) => g.seatId != null && g.id != current?.id),
        ];
        if (candidates.isEmpty) {
          children.add(Padding(padding: const EdgeInsets.all(16), child: Text(l10n.seatingNoGuests)));
        } else {
          children.add(Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(l10n.seatChooseGuest, style: Theme.of(context).textTheme.labelLarge),
          ));
          for (final guest in candidates) {
            children.add(ListTile(
              key: Key('seat.guest.${guest.id}'),
              leading: Icon(guest.seatId == null ? Icons.person_outline : Icons.swap_horiz),
              title: Text(guest.name),
              subtitle: Text([
                if ((guest.groupLabel ?? '').isNotEmpty) guest.groupLabel!,
                if (guest.seatId != null) l10n.seatLabel(index.labelOf(guest.seatId)),
              ].join(' · ')),
              onTap: () {
                context.read<EventBloc>().add(SeatAssignRequested(seatId, guest.id));
                Navigator.of(context).pop();
              },
            ));
          }
        }
      }
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: ListView(shrinkWrap: true, children: children),
    );
  }
}

class _Legend extends StatelessWidget {
  final String? hint;

  const _Legend({this.hint});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget dot(Color fill, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF64748B), width: 1.5),
              ),
            ),
            const SizedBox(width: 4),
            Text(text, style: Theme.of(context).textTheme.bodySmall),
          ],
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 16,
            alignment: WrapAlignment.center,
            children: [
              dot(const Color(0xFFFFFFFF), l10n.seatFree),
              dot(const Color(0xFF16A34A), l10n.seatMine),
              dot(const Color(0xFF94A3B8), l10n.seatTaken),
            ],
          ),
          if (hint != null) Text(hint!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Guests and where they sit, with "Seat…" (type a label) and "Unseat".
class _GuestSeats extends StatelessWidget {
  final EventDetail detail;
  final bool editable;
  final ValueChanged<String?> onHighlight;

  const _GuestSeats({required this.detail, required this.editable, required this.onHighlight});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final index = SeatIndex.of(detail.plan?.document);
    if (detail.guests.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(l10n.seatingNoGuests)));
    }
    final guests = [...detail.guests]..sort((a, b) {
        final seated = (a.seatId == null ? 0 : 1) - (b.seatId == null ? 0 : 1);
        return seated != 0 ? seated : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return ListView.builder(
      itemCount: guests.length,
      itemBuilder: (context, i) {
        final guest = guests[i];
        final seat = guest.seatId;
        return ListTile(
          dense: true,
          title: Text(guest.name),
          subtitle: Text(seat == null ? l10n.seatNotSeated : l10n.seatLabel(index.labelOf(seat))),
          onTap: seat == null ? null : () => onHighlight(seat),
          trailing: !editable
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      key: Key('seat.type.${guest.id}'),
                      onPressed: () => _typeSeat(context, guest, index),
                      child: Text(l10n.seatAction),
                    ),
                    if (seat != null)
                      IconButton(
                        tooltip: l10n.seatUnseat,
                        icon: const Icon(Icons.event_seat_outlined),
                        onPressed: () => context.read<EventBloc>().add(SeatAssignRequested(seat, null)),
                      ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _typeSeat(BuildContext context, Guest guest, SeatIndex index) async {
    final bloc = context.read<EventBloc>();
    final taken = {
      for (final entry in detail.seats.entries)
        if (entry.value.taken) entry.key,
    };
    final seatId = await showDialog<String>(
      context: context,
      builder: (_) => _SeatLabelDialog(guest: guest, index: index, taken: taken),
    );
    if (seatId != null) bloc.add(SeatAssignRequested(seatId, guest.id));
  }
}

/// "Seat…": type the label the plan shows ("A12", "7 · 3"); exactly one seat
/// must match, and a seat someone else holds is refused before anything is
/// sent.
class _SeatLabelDialog extends StatefulWidget {
  final Guest guest;
  final SeatIndex index;
  final Set<String> taken;

  const _SeatLabelDialog({required this.guest, required this.index, required this.taken});

  @override
  State<_SeatLabelDialog> createState() => _SeatLabelDialogState();
}

class _SeatLabelDialogState extends State<_SeatLabelDialog> {
  final _label = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final parsed = parseSeatInput(_label.text, widget.index);
    String? error;
    if (parsed.ambiguous.isNotEmpty) {
      error = l10n.seatAmbiguous(parsed.ambiguous.join(', '));
    } else if (parsed.unknown.isNotEmpty) {
      error = l10n.seatUnknown(parsed.unknown.join(', '));
    } else if (!parsed.isSingleSeat) {
      error = l10n.seatOneSeat;
    } else if (widget.taken.contains(parsed.ids.single)) {
      error = l10n.seatLabelTaken(widget.index.labelOf(parsed.ids.single));
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(parsed.ids.single);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.seatTitle(widget.guest.name)),
      content: TextField(
        key: const Key('seat.label'),
        controller: _label,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(labelText: l10n.seatLabelField, hintText: l10n.seatLabelHint, errorText: _error),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(key: const Key('seat.confirm'), onPressed: _submit, child: Text(l10n.seatAction)),
      ],
    );
  }
}
