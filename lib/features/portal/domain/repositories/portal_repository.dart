import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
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

  /// Forgets the portal tokens held for every business (on sign-out).
  void forgetTokens();
}
