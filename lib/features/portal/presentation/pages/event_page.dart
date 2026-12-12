import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/brand.dart';
import '../../../floor_plan/domain/services/seat_labels.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/usecases/portal_usecases.dart';
import '../bloc/event_bloc.dart';
import '../bloc/menu_cubit.dart';
import '../bloc/plan_edit_cubit.dart';
import '../widgets/guests_tab.dart';
import '../widgets/menu_tab.dart';
import '../widgets/plan_tab.dart';
import '../widgets/portal_labels.dart';
import '../widgets/seating_tab.dart';

/// One event, with a tab per module the business has on for it, in the
/// server's order (root docs/30 §3.3): Plan, Guests, Seating, Menu. An
/// older server that sends no modules gets the three tabs of docs/29.
class EventPage extends StatelessWidget {
  final String tenant;
  final PortalEvent event;
  final String? primaryColor;

  /// Who the menu is sent to ("Send to Acme Events").
  final String businessName;

  const EventPage({
    super.key,
    required this.tenant,
    required this.event,
    required this.businessName,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<EventBloc>(param1: EventRef(tenant, event.id))..add(const EventLoadRequested()),
        ),
        BlocProvider(create: (_) => getIt<PlanEditCubit>(param1: tenant)),
        BlocProvider(create: (_) => getIt<MenuCubit>(param1: EventRef(tenant, event.id))),
      ],
      child: BrandTheme(primaryColor: primaryColor, child: EventView(event: event, businessName: businessName)),
    );
  }
}

class EventView extends StatelessWidget {
  final PortalEvent event;
  final String businessName;

  const EventView({super.key, required this.event, required this.businessName});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        // The menu's dishes and totals follow the guest list, and the menu
        // module's state: read it again when either changes.
        BlocListener<EventBloc, EventState>(
          listenWhen: (a, b) => _menuInputs(a.detail) != _menuInputs(b.detail),
          listener: (context, state) {
            if (state.detail?.module(PortalModuleTypes.menu) == null) return;
            final menu = context.read<MenuCubit>();
            menu.load(quiet: menu.state.view != null);
          },
        ),
        BlocListener<MenuCubit, MenuState>(listenWhen: (a, b) => a.effectSeq != b.effectSeq, listener: _onMenuEffect),
      ],
      child: BlocConsumer<EventBloc, EventState>(
        listenWhen: (a, b) => a.effectSeq != b.effectSeq,
        listener: _onEffect,
        builder: (context, state) {
          final detail = state.detail;
          final tabs = detail?.tabs ?? const <PortalModule>[];
          final menuBusy = context.select<MenuCubit, bool>((cubit) => cubit.state.busy);
          return DefaultTabController(
            // A new set of tabs (a module switched on or off) starts over.
            key: ValueKey(tabs.map((t) => t.type).join(',')),
            length: tabs.length,
            child: Builder(
              builder: (context) => Scaffold(
                bottomNavigationBar: _bottomBar(context, tabs),
                appBar: AppBar(
                  title: Text(eventTitle(l10n, detail ?? event)),
                  bottom: PreferredSize(
                    preferredSize: Size.fromHeight(tabs.isEmpty ? 4 : kTextTabBarHeight + 4),
                    child: Column(
                      children: [
                        if (tabs.isNotEmpty)
                          TabBar(
                            isScrollable: tabs.length > 4,
                            tabAlignment: tabs.length > 4 ? TabAlignment.start : null,
                            tabs: [
                              for (final tab in tabs) Tab(key: Key('tab.${tab.type}'), text: _tabLabel(l10n, tab.type)),
                            ],
                          ),
                        SizedBox(
                          height: 4,
                          child: (state.busy || menuBusy) ? const LinearProgressIndicator() : null,
                        ),
                      ],
                    ),
                  ),
                ),
                body: _body(context, state, tabs),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The Menu tab's Save / Send, while that tab is the one shown.
  Widget? _bottomBar(BuildContext context, List<PortalModule> tabs) {
    if (!tabs.any((t) => t.type == PortalModuleTypes.menu)) return null;
    final controller = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => tabs[controller.index].type == PortalModuleTypes.menu
          ? MenuActionsBar(businessName: businessName)
          : const SizedBox.shrink(),
    );
  }

  static String _tabLabel(AppLocalizations l10n, String type) => switch (type) {
        PortalModuleTypes.plan => l10n.eventTabPlan,
        PortalModuleTypes.guests => l10n.eventTabGuests,
        PortalModuleTypes.seating => l10n.eventTabSeating,
        PortalModuleTypes.menu => l10n.eventTabMenu,
        _ => type,
      };

  Widget _tabBody(String type) => switch (type) {
        PortalModuleTypes.plan => const PlanTab(),
        PortalModuleTypes.guests => const GuestsTab(),
        PortalModuleTypes.seating => const SeatingTab(),
        _ => MenuTab(businessName: businessName),
      };

  /// What the menu view depends on in the event: who the guests are, their
  /// needs and replies, and the menu module itself.
  static String? _menuInputs(EventDetail? detail) {
    final menu = detail?.module(PortalModuleTypes.menu);
    if (menu == null) return null;
    return [
      '${menu.editable}|${menu.state}|${menu.closesAt}',
      for (final g in detail!.guests) '${g.id}|${g.name}|${g.rsvp}|${g.tags.join(',')}',
    ].join('\n');
  }

  Widget _body(BuildContext context, EventState state, List<PortalModule> tabs) {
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

    final readOnly = tabs.every((tab) => !tab.editable);
    return Column(
      children: [
        if (readOnly)
          MaterialBanner(
            content: Text(l10n.eventReadOnly),
            leading: const Icon(Icons.lock_outline),
            actions: const [SizedBox.shrink()],
          ),
        Expanded(
          // Swiping is off: on the plan a horizontal drag pans or moves
          // furniture, it must never flip the tab.
          child: tabs.isEmpty
              ? Center(child: Text(l10n.eventNothingHere))
              : TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: [for (final tab in tabs) _tabBody(tab.type)],
                ),
        ),
      ],
    );
  }

  void _onMenuEffect(BuildContext context, MenuState state) {
    final l10n = context.l10n;
    switch (state.effect) {
      case MenuSavedEffect():
        showSnack(context, l10n.menuSaved);
      case MenuSubmittedEffect():
        showSnack(context, l10n.menuSubmitted(businessName));
      case DishSavedEffect():
        showSnack(context, l10n.menuDishSaved);
      case MenuIncompleteEffect():
        showSnack(context, l10n.menuIncomplete);
      case MenuFailureEffect(:final failure):
        showSnack(context, failureText(l10n, failure));
      case MenuEventStaleEffect(:final failure):
        showSnack(context, failureText(l10n, failure));
        context.read<EventBloc>().add(const EventLoadRequested());
      case MenuConflictEffect():
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            key: const Key('menu.conflict'),
            title: Text(l10n.menuConflictTitle),
            content: Text(l10n.menuConflictBody),
            actions: [
              FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonClose)),
            ],
          ),
        );
      case null:
        break;
    }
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
