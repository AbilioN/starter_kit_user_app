import 'package:dartz/dartz.dart';

import '../../../../core/error/api_guard.dart';
import '../../../../core/error/failures.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/entities/payment_entities.dart';
import '../../domain/entities/plan_save_failures.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/entities/proposal_entities.dart';
import '../../domain/repositories/portal_repository.dart';
import '../datasources/portal_remote_data_source.dart';
import '../models/portal_models.dart';
import '../portal/portal_token_provider.dart';

class PortalRepositoryImpl implements PortalRepository {
  final PortalRemoteDataSource _remote;
  final PortalTokenProvider _tokens;

  PortalRepositoryImpl(this._remote, this._tokens);

  @override
  Future<Either<Failure, PortalMe>> me(String tenant) => guardApi(() => _remote.me(tenant));

  @override
  Future<Either<Failure, List<HomeSection>>> home(String tenant) => guardApi(() => _remote.home(tenant));

  @override
  Future<Either<Failure, List<PortalEvent>>> events(String tenant) => guardApi(() => _remote.events(tenant));

  @override
  Future<Either<Failure, EventDetail>> event(String tenant, String eventId) =>
      guardApi(() => _remote.event(tenant, eventId));

  @override
  Future<Either<Failure, EventDetail>> addGuests(String tenant, String eventId, List<GuestDraft> guests) =>
      guardApi(() => _remote.addGuests(tenant, eventId, guests));

  @override
  Future<Either<Failure, EventDetail>> updateGuest(String tenant, String eventId, String guestId, GuestDraft guest) =>
      guardApi(() => _remote.updateGuest(tenant, eventId, guestId, guest));

  @override
  Future<Either<Failure, EventDetail>> deleteGuest(String tenant, String eventId, String guestId) =>
      guardApi(() => _remote.deleteGuest(tenant, eventId, guestId));

  @override
  Future<Either<Failure, EventDetail>> setSeat(String tenant, String eventId, String seatId, String? guestId) =>
      guardApi(() => _remote.setSeat(tenant, eventId, seatId, guestId));

  @override
  Future<Either<Failure, List<ElementType>>> elementTypes(String tenant) => guardApi(() => _remote.elementTypes(tenant));

  @override
  Future<Either<Failure, EventDetail>> savePlan(
    String tenant,
    String eventId, {
    required int baseVersion,
    required PlanDocument document,
    int? structureVersion,
    bool unseatConfirmed = false,
  }) async {
    final result = await guardApi(() => _remote.savePlan(
          tenant,
          eventId,
          baseVersion: baseVersion,
          document: document,
          structureVersion: structureVersion,
          unseatConfirmed: unseatConfirmed,
        ));
    return result.leftMap(typedPlanFailure);
  }

  /// A 409 on a plan save, read into what the plan screen acts on.
  static Failure typedPlanFailure(Failure failure) {
    if (failure is! ApiFailure || failure.status != 409) return failure;
    switch (failure.code) {
      case 'unseat_required':
        return UnseatRequiredFailure(failure.message, UnseatedGuestModel.listFromConflict(failure.data));
      case 'sold_seat':
        return SoldSeatFailure(failure.message, UnseatedGuestModel.seatsFromConflict(failure.data));
      // The CRM names it `version_conflict`; an older build sent no code.
      case 'version_conflict':
      case null:
        final data = failure.data ?? const {};
        final by = data['updated_by'];
        return PlanVersionConflictFailure(
          failure.message,
          currentVersion: data['version'] is num ? (data['version'] as num).toInt() : null,
          updatedBy: by is Map ? by['name']?.toString() : (by is String ? by : null),
        );
      default:
        // `released`, `seat_taken`, `no_plan`: shown as they are.
        return failure;
    }
  }

  @override
  Future<Either<Failure, EventMenu>> eventMenu(String tenant, String eventId) =>
      guardApi(() => _remote.eventMenu(tenant, eventId));

  @override
  Future<Either<Failure, EventMenu>> saveEventMenu(
    String tenant,
    String eventId, {
    required int baseVersion,
    required MenuSelection selection,
  }) =>
      guardApi(() => _remote.saveEventMenu(tenant, eventId, baseVersion, selection));

  @override
  Future<Either<Failure, EventMenu>> submitEventMenu(String tenant, String eventId, {required int baseVersion}) =>
      guardApi(() => _remote.submitEventMenu(tenant, eventId, baseVersion));

  @override
  Future<Either<Failure, EventMenu>> setGuestDishes(
    String tenant,
    String eventId,
    String guestId,
    Map<String, String?> dishes,
  ) =>
      guardApi(() => _remote.setGuestDishes(tenant, eventId, guestId, dishes));

  @override
  Future<Either<Failure, EventCharges>> eventCharges(String tenant, String eventId) =>
      guardApi(() => _remote.eventCharges(tenant, eventId));

  @override
  Future<Either<Failure, PaymentResult>> simulatePayment(
    String tenant,
    String eventId,
    String chargeId, {
    required bool succeed,
  }) =>
      guardApi(() => _remote.simulatePayment(tenant, eventId, chargeId, succeed));

  @override
  Future<Either<Failure, List<ProposalSummary>>> proposals(String tenant) => guardApi(() => _remote.proposals(tenant));

  @override
  Future<Either<Failure, ProposalDetail>> proposal(String tenant, String proposalId) =>
      guardApi(() => _remote.proposal(tenant, proposalId));

  @override
  Future<Either<Failure, ProposalAccepted>> acceptProposal(
    String tenant,
    String proposalId, {
    required String signerName,
    required String? documentSha256,
  }) =>
      guardApi(() => _remote.acceptProposal(tenant, proposalId, signerName, documentSha256));

  @override
  Future<Either<Failure, ProposalDetail>> declineProposal(String tenant, String proposalId, {String? reason}) =>
      guardApi(() => _remote.declineProposal(tenant, proposalId, reason));

  @override
  Future<Either<Failure, List<int>>> proposalPdf(String tenant, String proposalId, {bool signed = false}) =>
      guardApi(() => _remote.proposalPdf(tenant, proposalId, signed));

  @override
  void forgetTokens() => _tokens.clear();
}
