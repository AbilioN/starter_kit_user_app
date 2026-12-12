import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../entities/menu_entities.dart';
import '../entities/payment_entities.dart';
import '../entities/proposal_entities.dart';
import '../entities/portal_entities.dart';

/// The CRM's portal API for one business (root docs/29 §5.7), reached with a
/// portal token the platform mints per business. Every method takes the
/// business's tenant; the token, its renewal and the address are behind
/// this interface.
///
/// Changes answer with the event as it now is, so a screen never shows a
/// guest list and a seat map from two different moments.
abstract class PortalRepository {
  Future<Either<Failure, PortalMe>> me(String tenant);

  Future<Either<Failure, List<HomeSection>>> home(String tenant);

  Future<Either<Failure, List<PortalEvent>>> events(String tenant);

  Future<Either<Failure, EventDetail>> event(String tenant, String eventId);

  Future<Either<Failure, EventDetail>> addGuests(String tenant, String eventId, List<GuestDraft> guests);

  Future<Either<Failure, EventDetail>> updateGuest(String tenant, String eventId, String guestId, GuestDraft guest);

  Future<Either<Failure, EventDetail>> deleteGuest(String tenant, String eventId, String guestId);

  /// Seats [guestId] there (moving them if they sat elsewhere), or empties the
  /// seat when [guestId] is null. 409 `seat_taken`.
  Future<Either<Failure, EventDetail>> setSeat(String tenant, String eventId, String seatId, String? guestId);

  /// The business's furniture palette, labels in the reader's language.
  Future<Either<Failure, List<ElementType>>> elementTypes(String tenant);

  /// Only with `can.rearrange` (403 `not_adaptable`). Fails with an
  /// `ApiFailure` whose code is `unseat_required` (data.guests), `sold_seat`
  /// (data.seats), `released`, or a 409 without a code when someone saved in
  /// between (data.version).
  Future<Either<Failure, EventDetail>> savePlan(
    String tenant,
    String eventId, {
    required int baseVersion,
    required PlanDocument document,
    int? structureVersion,
    bool unseatConfirmed = false,
  });

  /// The event's menu (root docs/30 §4.6). Every menu call fails with an
  /// `ApiFailure` coded `module_off` (403) when the business has the menu
  /// off for this event.
  Future<Either<Failure, EventMenu>> eventMenu(String tenant, String eventId);

  /// Saves the draft. 409 `menu_locked`, `version_conflict`, `released`;
  /// 422 with `errors` keyed `options.<group_id>`.
  Future<Either<Failure, EventMenu>> saveEventMenu(
    String tenant,
    String eventId, {
    required int baseVersion,
    required MenuSelection selection,
  });

  /// Sends the saved selection to the business. 422 `menu_incomplete`.
  Future<Either<Failure, EventMenu>> submitEventMenu(String tenant, String eventId, {required int baseVersion});

  /// A guest's dish per per-guest group; a null option goes back to the
  /// suggestion. 409 `menu_locked`.
  Future<Either<Failure, EventMenu>> setGuestDishes(
    String tenant,
    String eventId,
    String guestId,
    Map<String, String?> dishes,
  );

  /// The event's charges (root docs/31 §4.4). 403 `module_off` when the
  /// business has payments off for this event.
  Future<Either<Failure, EventCharges>> eventCharges(String tenant, String eventId);

  /// A SIMULATED payment of one charge: [succeed] chooses the outcome. A
  /// decline is a result, not a failure. 409 `charge_closed`, `released`,
  /// `payments_unavailable`; 403 `module_off`.
  Future<Either<Failure, PaymentResult>> simulatePayment(
    String tenant,
    String eventId,
    String chargeId, {
    required bool succeed,
  });

  /// The business's proposals to the person, newest first (root docs/32
  /// §5.2). A prospect reaches these and `me` / `home` only.
  Future<Either<Failure, List<ProposalSummary>>> proposals(String tenant);

  Future<Either<Failure, ProposalDetail>> proposal(String tenant, String proposalId);

  /// Accepting is signing: the name typed and the hash of the PDF shown.
  /// 409 `proposal_closed`, `proposal_expired`, `proposal_changed`,
  /// `date_taken`; 422.
  Future<Either<Failure, ProposalAccepted>> acceptProposal(
    String tenant,
    String proposalId, {
    required String signerName,
    required String? documentSha256,
  });

  Future<Either<Failure, ProposalDetail>> declineProposal(String tenant, String proposalId, {String? reason});

  /// The PDF the person reads (or, with [signed], the signed copy).
  Future<Either<Failure, List<int>>> proposalPdf(String tenant, String proposalId, {bool signed = false});

  /// Forgets the portal tokens held for every business (on sign-out).
  void forgetTokens();
}
