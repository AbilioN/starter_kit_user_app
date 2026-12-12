import '../../../../core/error/failures.dart';
import 'portal_entities.dart';

/// Why saving an event's plan was refused (root docs/28 §15.6, docs/29
/// §5.7), typed so the plan screen reacts to the reason without reading a
/// response body.

/// 409 `unseat_required`: these guests sit on seats the new drawing removes.
/// Saving again with `unseat_confirmed` takes them off their seats.
class UnseatRequiredFailure extends ApiFailure {
  final List<UnseatedGuest> guests;

  const UnseatRequiredFailure(super.message, this.guests)
      : super(status: 409, code: 'unseat_required');
}

/// 409 `sold_seat`: the drawing removes seats sold at the box office. Those
/// cannot be drawn away from the portal.
class SoldSeatFailure extends ApiFailure {
  final List<String> seatIds;

  const SoldSeatFailure(super.message, this.seatIds) : super(status: 409, code: 'sold_seat');
}

/// 409 without one of the codes above: someone saved in between. The plan
/// has to be reloaded; this save cannot be merged.
class PlanVersionConflictFailure extends ApiFailure {
  /// The version now saved, when the server says.
  final int? currentVersion;

  /// Who saved it, when the server says.
  final String? updatedBy;

  const PlanVersionConflictFailure(super.message, {this.currentVersion, this.updatedBy})
      : super(status: 409, code: 'version_conflict');
}
