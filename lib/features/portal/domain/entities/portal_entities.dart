import 'package:equatable/equatable.dart';

import '../../../floor_plan/domain/entities/plan_document.dart';
import 'portal_modules.dart';

export 'portal_modules.dart';

/// What the CRM's portal API describes (root docs/29 §5.7). Everything is
/// self-scoped: a client only ever sees their own events.

class PortalBusiness extends Equatable {
  final String name;
  final String? logoUrl;
  final String? primaryColor;

  const PortalBusiness({required this.name, this.logoUrl, this.primaryColor});

  @override
  List<Object?> get props => [name, logoUrl, primaryColor];
}

/// `GET /me`: who the person is in this business.
class PortalMe extends Equatable {
  final String name;
  final String email;
  final String? locale;
  final String? contactId;
  final String? contactName;
  final PortalBusiness business;

  /// `prospect` (proposals only) or `client` (root docs/32 §5.1). A server
  /// older than docs/32 sends none: everyone it admits is a client.
  final String? relationship;

  const PortalMe({
    required this.name,
    required this.email,
    this.locale,
    this.contactId,
    this.contactName,
    required this.business,
    this.relationship,
  });

  bool get isProspect => relationship == 'prospect';

  @override
  List<Object?> get props => [name, email, locale, contactId, contactName, business, relationship];
}

/// One section of the home screen, described by the server. Clients render
/// the types they know, in order, and skip the others.
class HomeSection extends Equatable {
  final String type;
  final String title;
  final int? count;

  const HomeSection({required this.type, required this.title, this.count});

  static const events = 'events';

  /// The business's proposals (root docs/32 §5.1): a prospect's only one.
  static const proposals = 'proposals';

  @override
  List<Object?> get props => [type, title, count];
}

/// held or confirmed; the portal never lists released events.
class EventStates {
  static const held = 'held';
  static const confirmed = 'confirmed';
  static const released = 'released';
}

/// A row of `GET /events`.
class PortalEvent extends Equatable {
  final String id;
  final String? title;
  final String? resourceName;

  /// ISO strings in the venue's zone: their date part IS the venue's day,
  /// so they are kept as written rather than converted (see [eventDays]).
  final String startsAt;
  final String endsAt;
  final String state;
  final String? holdExpiresAt;
  final int capacitySeated;
  final int guestCount;
  final int seatedCount;

  const PortalEvent({
    required this.id,
    this.title,
    this.resourceName,
    required this.startsAt,
    required this.endsAt,
    required this.state,
    this.holdExpiresAt,
    this.capacitySeated = 0,
    this.guestCount = 0,
    this.seatedCount = 0,
  });

  @override
  List<Object?> get props => [id, title, resourceName, startsAt, endsAt, state, holdExpiresAt, capacitySeated, guestCount, seatedCount];
}

/// What the client may do on an event. `guests` and `seat` hold while the
/// event is not released; `rearrange` also needs an adaptable space.
class EventPermissions extends Equatable {
  final bool guests;
  final bool seat;
  final bool rearrange;

  const EventPermissions({this.guests = false, this.seat = false, this.rearrange = false});

  @override
  List<Object?> get props => [guests, seat, rearrange];
}

class VersionedPlan {
  final int version;
  final PlanDocument document;

  const VersionedPlan({required this.version, required this.document});
}

/// The event's own plan: furniture and annotations, drawn over the room.
class EventPlan extends VersionedPlan {
  final Map<String, Object?> summary;
  final String? extrasTotal;
  final String? currency;
  final bool sellsSeats;

  const EventPlan({
    required super.version,
    required super.document,
    this.summary = const {},
    this.extrasTotal,
    this.currency,
    this.sellsSeats = false,
  });
}

/// Who sits on a seat. A seat sold at the box office is only `taken`: the
/// buyer is never named to a client.
class SeatOccupant extends Equatable {
  final String? guestId;
  final String? guestName;
  final bool taken;

  const SeatOccupant({this.guestId, this.guestName, this.taken = false});

  @override
  List<Object?> get props => [guestId, guestName, taken];
}

class GuestTags {
  static const child = 'child';
  static const vegetarian = 'vegetarian';
  static const vegan = 'vegan';
  static const accessibleSeat = 'accessible_seat';
  static const highChair = 'high_chair';

  static const all = [child, vegetarian, vegan, accessibleSeat, highChair];
}

class GuestRsvp {
  static const pending = 'pending';
  static const yes = 'yes';
  static const no = 'no';

  static const all = [pending, yes, no];
}

class Guest extends Equatable {
  final String id;
  final String name;
  final String? groupLabel;
  final List<String> tags;
  final String? allergyNote;
  final String rsvp;
  final String? seatId;

  const Guest({
    required this.id,
    required this.name,
    this.groupLabel,
    this.tags = const [],
    this.allergyNote,
    this.rsvp = GuestRsvp.pending,
    this.seatId,
  });

  @override
  List<Object?> get props => [id, name, groupLabel, tags, allergyNote, rsvp, seatId];
}

/// What a guest form sends: `{ name, group_label?, tags?, allergy_note?, rsvp? }`.
class GuestDraft extends Equatable {
  final String name;
  final String? groupLabel;
  final List<String>? tags;
  final String? allergyNote;
  final String? rsvp;

  const GuestDraft({required this.name, this.groupLabel, this.tags, this.allergyNote, this.rsvp});

  @override
  List<Object?> get props => [name, groupLabel, tags, allergyNote, rsvp];
}

/// `GET /events/{id}`.
class EventDetail extends PortalEvent {
  final EventPermissions can;

  /// The room, drawn locked underneath; null when the resource is not a space.
  final VersionedPlan? structure;

  /// Null when the resource is not a space: such an event has no plan.
  final EventPlan? plan;
  final Map<String, SeatOccupant> seats;
  final List<Guest> guests;

  /// The modules that are on, in the server's order (root docs/30 §3.3);
  /// null when the server is older than modules. Read [tabs] rather than
  /// this.
  final List<PortalModule>? modules;

  const EventDetail({
    required super.id,
    super.title,
    super.resourceName,
    required super.startsAt,
    required super.endsAt,
    required super.state,
    super.holdExpiresAt,
    super.capacitySeated,
    super.guestCount,
    super.seatedCount,
    this.can = const EventPermissions(),
    this.structure,
    this.plan,
    this.seats = const {},
    this.guests = const [],
    this.modules,
  });

  /// One tab per module this app knows, in the server's order. An older
  /// server sends no `modules`: then the three tabs `docs/29` built, each
  /// editable as `can` says.
  List<PortalModule> get tabs {
    final list = modules;
    if (list == null) {
      return [
        PortalModule(type: PortalModuleTypes.plan, editable: can.rearrange),
        PortalModule(type: PortalModuleTypes.guests, editable: can.guests),
        PortalModule(type: PortalModuleTypes.seating, editable: can.seat),
      ];
    }
    return [
      for (final module in list)
        if (PortalModuleTypes.known.contains(module.type)) module,
    ];
  }

  PortalModule? module(String type) {
    for (final module in tabs) {
      if (module.type == type) return module;
    }
    return null;
  }

  /// Whether the client may change what [type] shows: the module is on and
  /// editable.
  bool canEdit(String type) => module(type)?.editable ?? false;

  Guest? guestById(String? id) {
    if (id == null) return null;
    for (final guest in guests) {
      if (guest.id == id) return guest;
    }
    return null;
  }

  @override
  List<Object?> get props => [...super.props, can, structure?.version, plan?.version, seats, guests, modules];
}

/// A save refused because guests would lose their seats: who, and where.
class UnseatedGuest extends Equatable {
  final String guestId;
  final String? name;
  final String seatId;

  const UnseatedGuest({required this.guestId, this.name, required this.seatId});

  @override
  List<Object?> get props => [guestId, name, seatId];
}
