import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/brand.dart';
import '../../../floor_plan/domain/services/seat_labels.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/usecases/portal_usecases.dart';
import '../bloc/event_bloc.dart';
import '../bloc/plan_edit_cubit.dart';
import '../widgets/guests_tab.dart';
import '../widgets/plan_tab.dart';
import '../widgets/portal_labels.dart';
import '../widgets/seating_tab.dart';

/// One event, with three tabs: Plan, Guests, Seating (root docs/29 §6.4).
class EventPage extends StatelessWidget {
  final String tenant;
  final PortalEvent event;
  final String? primaryColor;

  const EventPage({super.key, required this.tenant, required this.event, this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<EventBloc>(param1: EventRef(tenant, event.id))..add(const EventLoadRequested()),
        ),
        BlocProvider(create: (_) => getIt<PlanEditCubit>(param1: tenant)),
      ],
      child: BrandTheme(primaryColor: primaryColor, child: EventView(event: event)),
    );
  }
}

class EventView extends StatelessWidget {
  final PortalEvent event;

  const EventView({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<EventBloc, EventState>(
      listenWhen: (a, b) => a.effectSeq != b.effectSeq,
      listener: _onEffect,
      builder: (context, state) {
        final detail = state.detail;
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(eventTitle(l10n, detail ?? event)),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(kTextTabBarHeight + 4),
                child: Column(
                  children: [
                    TabBar(tabs: [
                      Tab(text: l10n.eventTabPlan),
                      Tab(text: l10n.eventTabGuests),
                      Tab(text: l10n.eventTabSeating),
                    ]),
                    SizedBox(height: 4, child: state.busy ? const LinearProgressIndicator() : null),
                  ],
                ),
              ),
            ),
            body: _body(context, state),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, EventState state) {
    final l10n = context.l10n;
    final detail = state.detail;
    if (detail == null) {
      if (state.loadFailure == null) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(failureText(l10n, state.loadFailure!))),
            TextButton(
              onPressed: () => context.read<EventBloc>().add(const EventLoadRequested()),
              child: Text(l10n.commonRetry),
            ),
          ],
        ),
      );
    }

    final readOnly = !detail.can.guests && !detail.can.seat && !detail.can.rearrange;
    return Column(
      children: [
        if (readOnly)
          MaterialBanner(
            content: Text(l10n.eventReadOnly),
            leading: const Icon(Icons.lock_outline),
            actions: const [SizedBox.shrink()],
          ),
        const Expanded(
          // Swiping is off: on the plan a horizontal drag pans or moves
          // furniture, it must never flip the tab.
          child: TabBarView(
            physics: NeverScrollableScrollPhysics(),
            children: [PlanTab(), GuestsTab(), SeatingTab()],
          ),
        ),
      ],
    );
  }

  void _onEffect(BuildContext context, EventState state) {
    final l10n = context.l10n;
    final effect = state.effect;
    final index = SeatIndex.of(state.detail?.plan?.document);
    switch (effect) {
      case GuestsAddedEffect(:final count):
        showSnack(context, l10n.guestsAdded(count));
      case GuestSavedEffect():
        showSnack(context, l10n.commonSaved);
      case GuestRemovedEffect():
        showSnack(context, l10n.guestRemoved);
      case SeatChangedEffect(:final guestName, :final seatId):
        showSnack(
          context,
          (guestName != null && seatId != null) ? l10n.seatSeatedAt(guestName, index.labelOf(seatId)) : l10n.seatEmptied,
        );
      case FailureEffect(:final failure):
        showSnack(context, failureText(l10n, failure));
      case PlanSavedEffect():
        final plan = state.detail?.plan;
        if (plan != null) context.read<PlanEditCubit>().reset(plan);
        showSnack(context, l10n.planSaved);
      case SoldSeatEffect(:final seatIds):
        showSnack(context, l10n.planSoldSeat(seatIds.map(index.labelOf).join(', ')));
      case UnseatRequiredEffect(:final guests, :final save):
        _askUnseat(context, guests, save, index);
      case PlanConflictEffect(:final updatedBy):
        _conflict(context, updatedBy);
      case null:
        break;
    }
  }

  Future<void> _askUnseat(
    BuildContext context,
    List<UnseatedGuest> guests,
    PlanSaveRequested save,
    SeatIndex index,
  ) async {
    final l10n = context.l10n;
    final bloc = context.read<EventBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        key: const Key('unseat.dialog'),
        title: Text(l10n.planUnseatTitle),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.planUnseatBody(guests.length)),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final guest in guests)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.person_outline),
                        title: Text(guest.name ?? '—'),
                        // Named by the SAVED plan: the new drawing no longer has the seat.
                        subtitle: Text(l10n.seatLabel(index.labelOf(guest.seatId))),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.planUnseatKeep)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.planUnseatConfirm)),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(PlanSaveRequested(
        document: save.document,
        baseVersion: save.baseVersion,
        structureVersion: save.structureVersion,
        unseatConfirmed: true,
      ));
    } else if (context.mounted) {
      showSnack(context, l10n.planUnseatKept);
    }
  }

  Future<void> _conflict(BuildContext context, String? updatedBy) async {
    final l10n = context.l10n;
    final bloc = context.read<EventBloc>();
    final edit = context.read<PlanEditCubit>();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.planConflictTitle),
        content: Text(updatedBy == null ? l10n.planConflictBody : l10n.planConflictBodyBy(updatedBy)),
        actions: [
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.planReload)),
        ],
      ),
    );
    // The working copy is dropped: the plan screen follows what loads next.
    final plan = bloc.state.detail?.plan;
    if (plan != null) edit.reset(plan);
    bloc.add(const EventLoadRequested());
  }
}
