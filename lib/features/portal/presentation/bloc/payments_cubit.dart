import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/payment_entities.dart';
import '../../domain/usecases/payment_usecases.dart';
import '../../domain/usecases/portal_usecases.dart';

/// Something the screen shows once. A decline and a refusal are told in
/// the pay dialog itself ([PaymentAttempt]); these are what outlives it.
sealed class PaymentsEffect {
  const PaymentsEffect();
}

/// The simulation succeeded: the charge is paid, with this reference.
class PaymentSucceededEffect extends PaymentsEffect {
  final String? reference;

  const PaymentSucceededEffect(this.reference);
}

/// The event changed under the person (payments switched off, the event
/// released, gone): it has to be read again.
class PaymentsEventStaleEffect extends PaymentsEffect {
  final Failure failure;

  const PaymentsEventStaleEffect(this.failure);
}

/// What one simulated payment came to, for the dialog that asked for it:
/// an answer from the server (succeeded or declined), or a refusal.
class PaymentAttempt {
  final PaymentResult? result;
  final Failure? failure;

  /// The refusal means the event itself must be read again: the dialog has
  /// nothing left to offer and closes.
  final bool stale;

  const PaymentAttempt.answered(PaymentResult this.result)
      : failure = null,
        stale = false;

  const PaymentAttempt.refused(Failure this.failure, {this.stale = false}) : result = null;

  bool get succeeded => result?.succeeded ?? false;

  bool get declined => result != null && !result!.succeeded;
}

class PaymentsState extends Equatable {
  final EventCharges? charges;
  final bool loading;
  final Failure? loadFailure;

  /// The charge whose payment is on its way, if any.
  final String? paying;
  final PaymentsEffect? effect;
  final int effectSeq;

  const PaymentsState({
    this.charges,
    this.loading = false,
    this.loadFailure,
    this.paying,
    this.effect,
    this.effectSeq = 0,
  });

  bool get busy => paying != null;

  PaymentsState copyWith({
    EventCharges? charges,
    bool? loading,
    Failure? Function()? loadFailure,
    String? Function()? paying,
    PaymentsEffect? effect,
  }) =>
      PaymentsState(
        charges: charges ?? this.charges,
        loading: loading ?? this.loading,
        loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
        paying: paying != null ? paying() : this.paying,
        effect: effect ?? this.effect,
        effectSeq: effect != null ? effectSeq + 1 : effectSeq,
      );

  @override
  List<Object?> get props => [charges, loading, loadFailure, paying, effectSeq];
}

/// The Payments tab (root docs/31 §6): the event's charges and their
/// simulated payment.
class PaymentsCubit extends Cubit<PaymentsState> {
  final EventRef ref;
  final GetEventChargesUseCase getCharges;
  final SimulatePaymentUseCase simulatePayment;

  PaymentsCubit({required this.ref, required this.getCharges, required this.simulatePayment})
      : super(const PaymentsState());

  /// Reads the charges. A [quiet] reload leaves the screen as it was when it
  /// fails.
  Future<void> load({bool quiet = false}) async {
    if (isClosed) return;
    if (!quiet || state.charges == null) emit(state.copyWith(loading: true, loadFailure: () => null));
    final result = await getCharges(ref);
    if (isClosed) return;
    result.fold(
      (failure) {
        if (quiet && state.charges != null) return emit(state.copyWith(loading: false));
        emit(state.copyWith(loading: false, loadFailure: () => failure));
      },
      (charges) => emit(state.copyWith(loading: false, loadFailure: () => null, charges: charges)),
    );
  }

  /// Simulates paying [chargeId] with the outcome the person chose. Null
  /// when nothing was sent (nothing loaded, or a payment already on its
  /// way).
  Future<PaymentAttempt?> pay(String chargeId, {required bool succeed}) async {
    final charges = state.charges;
    if (charges == null || state.busy) return null;
    emit(state.copyWith(paying: () => chargeId));
    final result = await simulatePayment(SimulatePaymentParams(ref, chargeId, succeed: succeed));
    if (isClosed) return null;
    return result.fold(
      _refused,
      (paid) {
        // A decline changes nothing on the server, but the answer still
        // carries the charge and totals as they are: shown as answered.
        emit(state.copyWith(
          paying: () => null,
          charges: (state.charges ?? charges).withCharge(paid.charge, paid.totals),
          effect: paid.succeeded ? PaymentSucceededEffect(paid.charge.reference) : null,
        ));
        return PaymentAttempt.answered(paid);
      },
    );
  }

  /// A refusal. When it means the charges on screen are out of date (paid
  /// or cancelled meanwhile, the event released), they are read again
  /// while [PaymentsState.paying] still holds every Pay button: otherwise a
  /// quick second tap would pay the stale charge and be refused again.
  Future<PaymentAttempt> _refused(Failure failure) async {
    final api = failure is ApiFailure ? failure : null;
    final code = api?.code;
    final stale = code == 'module_off' || code == 'released' || api?.status == 404;
    if (stale) emit(state.copyWith(effect: PaymentsEventStaleEffect(failure)));
    if (stale || code == 'charge_closed') await load(quiet: true);
    if (!isClosed) emit(state.copyWith(paying: () => null));
    return PaymentAttempt.refused(failure, stale: stale);
  }
}
