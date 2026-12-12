import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../../domain/entities/plan_save_failures.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/usecases/portal_usecases.dart';

sealed class EventEvent extends Equatable {
  const EventEvent();

  @override
  List<Object?> get props => [];
}

class EventLoadRequested extends EventEvent {
  const EventLoadRequested();
}

class GuestsAddRequested extends EventEvent {
  final List<GuestDraft> guests;

  const GuestsAddRequested(this.guests);

  @override
  List<Object?> get props => [guests];
}

class GuestUpdateRequested extends EventEvent {
  final String guestId;
  final GuestDraft guest;

  const GuestUpdateRequested(this.guestId, this.guest);

  @override
  List<Object?> get props => [guestId, guest];
}

class GuestDeleteRequested extends EventEvent {
  final String guestId;

  const GuestDeleteRequested(this.guestId);

  @override
  List<Object?> get props => [guestId];
}

/// [guestId] null empties the seat.
class SeatAssignRequested extends EventEvent {
  final String seatId;
  final String? guestId;

  const SeatAssignRequested(this.seatId, this.guestId);

  @override
  List<Object?> get props => [seatId, guestId];
}

class PlanSaveRequested extends EventEvent {
  final PlanDocument document;
  final int baseVersion;
  final int? structureVersion;
  final bool unseatConfirmed;

  const PlanSaveRequested({
    required this.document,
    required this.baseVersion,
    this.structureVersion,
    this.unseatConfirmed = false,
  });

  @override
  List<Object?> get props => [identityHashCode(document), baseVersion, structureVersion, unseatConfirmed];
}

/// Something the screen shows once: a confirmation, a refusal, a question.
sealed class EventEffect {
  const EventEffect();
}

class GuestsAddedEffect extends EventEffect {
  final int count;

  const GuestsAddedEffect(this.count);
}

class GuestSavedEffect extends EventEffect {
  const GuestSavedEffect();
}

class GuestRemovedEffect extends EventEffect {
  const GuestRemovedEffect();
}

/// A guest seated (with who and where) or a seat emptied (both null).
class SeatChangedEffect extends EventEffect {
  final String? guestName;
  final String? seatId;

  const SeatChangedEffect({this.guestName, this.seatId});
}

class PlanSavedEffect extends EventEffect {
  const PlanSavedEffect();
}

class FailureEffect extends EventEffect {
  final Failure failure;

  const FailureEffect(this.failure);
}

/// The save would take guests off their seats: ask, then send it again with
/// `unseat_confirmed`.
class UnseatRequiredEffect extends EventEffect {
  final List<UnseatedGuest> guests;
  final PlanSaveRequested save;

  const UnseatRequiredEffect(this.guests, this.save);
}

class SoldSeatEffect extends EventEffect {
  final List<String> seatIds;

  const SoldSeatEffect(this.seatIds);
}

/// Someone saved in between: the plan must be reloaded.
class PlanConflictEffect extends EventEffect {
  final String? updatedBy;

  const PlanConflictEffect(this.updatedBy);
}

class EventState extends Equatable {
  final EventDetail? detail;
  final bool loading;
  final Failure? loadFailure;

  /// A change is on its way to the server.
  final bool busy;
  final EventEffect? effect;

  /// Grows with every effect, so the same effect twice is still shown twice.
  final int effectSeq;

  const EventState({
    this.detail,
    this.loading = false,
    this.loadFailure,
    this.busy = false,
    this.effect,
    this.effectSeq = 0,
  });

  EventState copyWith({
    EventDetail? detail,
    bool? loading,
    Failure? Function()? loadFailure,
    bool? busy,
    EventEffect? effect,
  }) =>
      EventState(
        detail: detail ?? this.detail,
        loading: loading ?? this.loading,
        loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
        busy: busy ?? this.busy,
        effect: effect ?? this.effect,
        effectSeq: effect != null ? effectSeq + 1 : effectSeq,
      );

  @override
  List<Object?> get props => [detail, loading, loadFailure, busy, effectSeq];
}

/// One event in the portal: its plan, its guests and their seats (root
/// docs/29 §6.4). Every change answers with the event as it now is, so the
/// three tabs always show the same moment.
class EventBloc extends Bloc<EventEvent, EventState> {
  final EventRef ref;
  final GetEventUseCase getEvent;
  final AddGuestsUseCase addGuests;
  final UpdateGuestUseCase updateGuest;
  final DeleteGuestUseCase deleteGuest;
  final SetSeatUseCase setSeat;
  final SavePlanUseCase savePlan;

  EventBloc({
    required this.ref,
    required this.getEvent,
    required this.addGuests,
    required this.updateGuest,
    required this.deleteGuest,
    required this.setSeat,
    required this.savePlan,
  }) : super(const EventState()) {
    on<EventLoadRequested>(_onLoad);
    on<GuestsAddRequested>((event, emit) => _change(
          emit,
          () => addGuests(AddGuestsParams(ref, event.guests)),
          (_) => GuestsAddedEffect(event.guests.where((g) => g.name.trim().isNotEmpty).length),
        ));
    on<GuestUpdateRequested>((event, emit) => _change(
          emit,
          () => updateGuest(UpdateGuestParams(ref, event.guestId, event.guest)),
          (_) => const GuestSavedEffect(),
        ));
    on<GuestDeleteRequested>((event, emit) => _change(
          emit,
          () => deleteGuest(DeleteGuestParams(ref, event.guestId)),
          (_) => const GuestRemovedEffect(),
        ));
    on<SeatAssignRequested>((event, emit) => _change(
          emit,
          () => setSeat(SetSeatParams(ref, event.seatId, event.guestId)),
          (detail) => SeatChangedEffect(
            guestName: detail.guestById(event.guestId)?.name,
            seatId: event.guestId == null ? null : event.seatId,
          ),
        ));
    on<PlanSaveRequested>(_onSavePlan);
  }

  Future<void> _onLoad(EventLoadRequested event, Emitter<EventState> emit) async {
    emit(state.copyWith(loading: true, loadFailure: () => null));
    final result = await getEvent(ref);
    result.fold(
      (failure) => emit(state.copyWith(loading: false, loadFailure: () => failure)),
      (detail) => emit(state.copyWith(loading: false, detail: detail)),
    );
  }

  Future<void> _change(
    Emitter<EventState> emit,
    Future<Either<Failure, EventDetail>> Function() call,
    EventEffect Function(EventDetail detail) onSuccess,
  ) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await call();
    await result.fold(
      (failure) async => _refused(emit, failure),
      (detail) async => emit(state.copyWith(busy: false, detail: detail, effect: onSuccess(detail))),
    );
  }

  Future<void> _onSavePlan(PlanSaveRequested event, Emitter<EventState> emit) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await savePlan(SavePlanParams(
      event: ref,
      baseVersion: event.baseVersion,
      document: event.document,
      structureVersion: event.structureVersion,
      unseatConfirmed: event.unseatConfirmed,
    ));
    await result.fold(
      (failure) async {
        switch (failure) {
          case UnseatRequiredFailure(:final guests):
            emit(state.copyWith(busy: false, effect: UnseatRequiredEffect(guests, event)));
          case SoldSeatFailure(:final seatIds):
            emit(state.copyWith(busy: false, effect: SoldSeatEffect(seatIds)));
          case PlanVersionConflictFailure(:final updatedBy):
            emit(state.copyWith(busy: false, effect: PlanConflictEffect(updatedBy)));
          default:
            await _refused(emit, failure);
        }
      },
      (detail) async => emit(state.copyWith(busy: false, detail: detail, effect: const PlanSavedEffect())),
    );
  }

  /// A refusal is shown; one that says the event changed under the person
  /// (released, not adaptable any more, a module switched off, gone) also
  /// reloads it, so the screen stops offering what can no longer be done.
  Future<void> _refused(Emitter<EventState> emit, Failure failure) async {
    emit(state.copyWith(busy: false, effect: FailureEffect(failure)));
    final stale = failure is ApiFailure &&
        (failure.code == 'released' ||
            failure.code == 'not_adaptable' ||
            failure.code == 'seat_taken' ||
            failure.code == 'module_off' ||
            failure.status == 404);
    if (!stale) return;
    final reloaded = await getEvent(ref);
    reloaded.fold((_) {}, (detail) => emit(state.copyWith(detail: detail)));
  }
}
