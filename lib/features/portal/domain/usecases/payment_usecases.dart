import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/payment_entities.dart';
import '../repositories/portal_repository.dart';
import 'portal_usecases.dart';

/// The event's charges and their simulated payment (root docs/31 §4).

class GetEventChargesUseCase implements UseCase<EventCharges, EventRef> {
  final PortalRepository repository;

  GetEventChargesUseCase(this.repository);

  @override
  Future<Either<Failure, EventCharges>> call(EventRef ref) => repository.eventCharges(ref.tenant, ref.eventId);
}

class SimulatePaymentParams extends Equatable {
  final EventRef event;
  final String chargeId;

  /// The outcome the person chose for the simulation.
  final bool succeed;

  const SimulatePaymentParams(this.event, this.chargeId, {required this.succeed});

  @override
  List<Object?> get props => [event, chargeId, succeed];
}

class SimulatePaymentUseCase implements UseCase<PaymentResult, SimulatePaymentParams> {
  final PortalRepository repository;

  SimulatePaymentUseCase(this.repository);

  @override
  Future<Either<Failure, PaymentResult>> call(SimulatePaymentParams params) => repository.simulatePayment(
        params.event.tenant,
        params.event.eventId,
        params.chargeId,
        succeed: params.succeed,
      );
}
