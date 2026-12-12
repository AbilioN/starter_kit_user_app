import '../../../../core/config/platform_config.dart';
import '../../../../core/utils/json_read.dart';
import '../../../floor_plan/data/models/plan_document_model.dart';
import '../../domain/entities/portal_entities.dart';

/// JSON readers for the CRM portal API's shapes (root docs/29 §5.7).

class PortalMeModel {
  /// `{ name, email, locale, relationship, contact: { id, name }, business:
  /// { name, logo_url, primary_color } }`.
  static PortalMe fromJson(dynamic raw) {
    final json = asMap(raw, 'portal me');
    final contact = asMapOrNull(json['contact']) ?? const {};
    final business = asMapOrNull(json['business']) ?? const {};
    final logo = readStringOrNull(business, 'logo_url');
    return PortalMe(
      name: readString(json, 'name'),
      email: readString(json, 'email'),
      locale: readStringOrNull(json, 'locale'),
      contactId: readStringOrNull(contact, 'id'),
      contactName: readStringOrNull(contact, 'name'),
      relationship: readStringOrNull(json, 'relationship'),
      business: PortalBusiness(
        name: readString(business, 'name'),
        logoUrl: logo == null ? null : PlatformConfig.rewriteLoopback(logo),
        primaryColor: readStringOrNull(business, 'primary_color'),
      ),
    );
  }
}

class HomeModel {
  /// `{ sections: [{ type, title, count }] }`.
  static List<HomeSection> fromJson(dynamic raw) {
    final json = asMap(raw, 'home');
    return [
      for (final item in asList(json['sections']))
        if (asMapOrNull(item) case final Map<String, dynamic> s)
          HomeSection(
            type: readString(s, 'type'),
            title: readString(s, 'title'),
            count: readIntOrNull(s, 'count'),
          ),
    ];
  }
}

class PortalEventModel {
  /// `[{ id, title, resource: { name }, starts_at, ends_at, state,
  /// hold_expires_at, capacity_seated, guest_count, seated_count }]`.
  static List<PortalEvent> listFromJson(dynamic raw) {
    final rows = raw is Map ? asList(raw['data'] ?? raw['events']) : asList(raw);
    return [for (final row in rows) fromJson(row)];
  }

  static PortalEvent fromJson(dynamic raw) {
    final json = asMap(raw, 'event');
    return PortalEvent(
      id: readString(json, 'id'),
      title: readStringOrNull(json, 'title'),
      resourceName: _resourceName(json),
      startsAt: readString(json, 'starts_at'),
      endsAt: readString(json, 'ends_at'),
      state: readString(json, 'state', EventStates.confirmed),
      holdExpiresAt: readStringOrNull(json, 'hold_expires_at'),
      capacitySeated: readInt(json, 'capacity_seated'),
      guestCount: readInt(json, 'guest_count'),
      seatedCount: readInt(json, 'seated_count'),
    );
  }

  static String? _resourceName(Map<String, dynamic> json) {
    final resource = json['resource'];
    if (resource is Map) return readStringOrNull(asMap(resource), 'name');
    return resource is String ? resource : null;
  }
}

class EventDetailModel {
  /// Whether a body is a whole event detail, so a change answered with one
  /// can be shown without asking again.
  static bool looksLikeDetail(dynamic raw) =>
      raw is Map && raw.containsKey('id') && raw.containsKey('can') && raw.containsKey('guests');

  /// The row's fields plus `{ can, structure, plan, seats, guests }`.
  static EventDetail fromJson(dynamic raw) {
    final json = asMap(raw, 'event detail');
    final row = PortalEventModel.fromJson(json);
    final can = asMapOrNull(json['can']) ?? const {};
    final structure = asMapOrNull(json['structure']);
    final plan = asMapOrNull(json['plan']);

    final structureDoc = structure == null ? null : PlanDocumentModel.fromJsonOrNull(structure['document']);
    final planDoc = plan == null ? null : PlanDocumentModel.fromJsonOrNull(plan['document']);

    final seats = <String, SeatOccupant>{};
    asMapOrNull(json['seats'])?.forEach((seatId, value) {
      final s = asMapOrNull(value);
      if (s == null) return;
      seats[seatId] = SeatOccupant(
        guestId: readStringOrNull(s, 'guest_id'),
        guestName: readStringOrNull(s, 'guest_name'),
        taken: readBool(s, 'taken') || readStringOrNull(s, 'sale_id') != null,
      );
    });

    final guests = [for (final g in asList(json['guests'])) GuestModel.fromJson(g)];

    return EventDetail(
      id: row.id,
      title: row.title,
      resourceName: row.resourceName,
      startsAt: row.startsAt,
      endsAt: row.endsAt,
      state: row.state,
      holdExpiresAt: row.holdExpiresAt,
      capacitySeated: row.capacitySeated,
      // Counted from the list when the detail leaves the counters out.
      guestCount: json.containsKey('guest_count') ? row.guestCount : guests.length,
      seatedCount: json.containsKey('seated_count') ? row.seatedCount : guests.where((g) => g.seatId != null).length,
      can: EventPermissions(
        guests: readBool(can, 'guests'),
        seat: readBool(can, 'seat'),
        rearrange: readBool(can, 'rearrange'),
      ),
      structure: structureDoc == null
          ? null
          : VersionedPlan(version: readInt(structure!, 'version'), document: structureDoc),
      plan: planDoc == null
          ? null
          : EventPlan(
              version: readInt(plan!, 'version', readInt(plan, 'current_version')),
              document: planDoc,
              summary: asMapOrNull(plan['summary']) ?? const {},
              extrasTotal: readStringOrNull(plan, 'extras_total'),
              currency: readStringOrNull(plan, 'currency'),
              sellsSeats: readBool(plan, 'sells_seats'),
            ),
      seats: seats,
      guests: guests,
      modules: json['modules'] is List ? PortalModuleModel.listFromJson(json['modules']) : null,
    );
  }
}

class PortalModuleModel {
  /// `[{ type, editable, state?, closes_at? }]`, in the server's order.
  static List<PortalModule> listFromJson(dynamic raw) => [
        for (final item in asList(raw))
          if (asMapOrNull(item) case final Map<String, dynamic> m)
            if (readStringOrNull(m, 'type') case final String type)
              PortalModule(
                type: type,
                editable: readBool(m, 'editable'),
                state: readStringOrNull(m, 'state'),
                closesAt: readStringOrNull(m, 'closes_at'),
              ),
      ];
}

class GuestModel {
  /// `{ id, name, group_label, tags, allergy_note, rsvp, seat_id }`.
  static Guest fromJson(dynamic raw) {
    final json = asMap(raw, 'guest');
    return Guest(
      id: readString(json, 'id'),
      name: readString(json, 'name'),
      groupLabel: readStringOrNull(json, 'group_label'),
      tags: [for (final t in asList(json['tags'])) '$t'],
      allergyNote: readStringOrNull(json, 'allergy_note'),
      rsvp: readString(json, 'rsvp', GuestRsvp.pending),
      seatId: readStringOrNull(json, 'seat_id'),
    );
  }

  static Map<String, dynamic> draftToJson(GuestDraft draft) => {
        'name': draft.name,
        'group_label': draft.groupLabel,
        if (draft.tags != null) 'tags': draft.tags,
        'allergy_note': draft.allergyNote,
        if (draft.rsvp != null) 'rsvp': draft.rsvp,
      };
}

class UnseatedGuestModel {
  /// A 409 `unseat_required`'s `data.guests`: `[{ guest_id, name, seat_id }]`.
  static List<UnseatedGuest> listFromConflict(Map<String, dynamic>? data) => [
        for (final item in asList(data?['guests']))
          if (asMapOrNull(item) case final Map<String, dynamic> g)
            UnseatedGuest(
              guestId: readString(g, 'guest_id'),
              name: readStringOrNull(g, 'name'),
              seatId: readString(g, 'seat_id'),
            ),
      ];

  /// A 409 `sold_seat`'s `data.seats`: seat ids.
  static List<String> seatsFromConflict(Map<String, dynamic>? data) =>
      [for (final s in asList(data?['seats'])) '$s'];
}
