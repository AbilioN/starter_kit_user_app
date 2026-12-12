import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/core/network/api_exception.dart';
import 'package:starter_kit/features/floor_plan/data/models/plan_document_model.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/element_type.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/data/repositories/portal_repository_impl.dart';
import 'package:starter_kit/features/portal/domain/entities/plan_save_failures.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';

import '../../helpers/plans.dart';
import '../../helpers/portal_fixtures.dart';

/// Every portal answer the app reads, in the shapes root docs/29 §5.7 gives
/// and the CRM's PortalEvents builds (fixtures in helpers/portal_fixtures.dart).
void main() {
  test('GET /me', () {
    final me = PortalMeModel.fromJson({
      'name': 'Ana Lima',
      'email': 'ana@example.test',
      'locale': 'pt',
      'contact': {'id': '42', 'name': 'Ana Lima'},
      'business': {'name': 'Acme Events', 'logo_url': 'https://cdn.example.test/acme.png', 'primary_color': '#0EA5E9'},
    });
    expect(me.name, 'Ana Lima');
    expect(me.contactId, '42');
    expect(me.business.name, 'Acme Events');
    expect(me.business.primaryColor, '#0EA5E9');
    // The CRM sends no e-mail when it only knows a placeholder address.
    expect(PortalMeModel.fromJson({'name': 'A', 'email': null, 'business': {'name': 'B'}}).email, '');
  });

  test('GET /home: known and unknown section types, in order', () {
    final sections = HomeModel.fromJson({
      'sections': [
        {'type': 'events', 'title': 'Your events', 'count': 2},
        {'type': 'invoices', 'title': 'Invoices', 'count': 1},
      ],
    });
    expect(sections.map((s) => s.type), ['events', 'invoices']);
    expect(sections.first.title, 'Your events');
    expect(sections.first.count, 2);
  });

  group('GET /events', () {
    test('a bare array of rows', () {
      final events = PortalEventModel.listFromJson([
        eventRow(),
        {...eventRow(), 'id': 'e2', 'title': null, 'state': 'held', 'hold_expires_at': '2027-01-10T12:00:00+00:00', 'capacity_seated': null},
      ]);
      expect(events, hasLength(2));
      final first = events.first;
      expect(first.title, 'Ana & Rui');
      expect(first.resourceName, 'Sea Hall');
      expect(first.state, EventStates.confirmed);
      expect(first.capacitySeated, 120);
      expect(first.guestCount, 3);
      expect(first.seatedCount, 1);
      final held = events.last;
      expect(held.title, isNull);
      expect(held.state, EventStates.held);
      expect(held.holdExpiresAt, '2027-01-10T12:00:00+00:00');
      expect(held.capacitySeated, 0);
    });

    test('a wrapped list is read too', () {
      expect(PortalEventModel.listFromJson({'data': [eventRow()]}), hasLength(1));
    });
  });

  group('GET /events/{id}', () {
    test('can, structure, plan, seats and guests', () {
      final detail = EventDetailModel.fromJson(eventDetailJson());
      expect(detail.can.rearrange, isTrue);
      expect(detail.structure?.version, 4);
      expect(detail.structure?.document.elements.single.kind, PlanKinds.polyline);
      expect(detail.plan?.version, 7);
      expect(detail.plan?.document.elements, hasLength(4));
      expect(detail.plan?.currency, 'EUR');
      expect(detail.plan?.extrasTotal, '0.00');
      expect(detail.seats['t1s1']?.guestId, 'g1');
      expect(detail.seats['t1s1']?.taken, isFalse);
      expect(detail.seats['c5']?.taken, isTrue);
      expect(detail.seats['c5']?.guestId, isNull);
      expect(detail.guests, hasLength(3));
      final ana = detail.guestById('g1')!;
      expect(ana.tags, ['vegetarian', 'accessible_seat']);
      expect(ana.allergyNote, 'Peanuts');
      expect(ana.rsvp, GuestRsvp.yes);
      expect(ana.seatId, 't1s1');
      expect(detail.guestById('g2')!.groupLabel, isNull);
    });

    test('an event without a plan (not a space)', () {
      final detail = EventDetailModel.fromJson({
        ...eventRow(),
        'can': {'guests': true, 'seat': true, 'rearrange': false},
        'structure': null,
        'plan': null,
        'seats': {},
        'guests': [],
      });
      expect(detail.plan, isNull);
      expect(detail.structure, isNull);
      expect(detail.guests, isEmpty);
    });

    test('a released event can do nothing', () {
      final detail = EventDetailModel.fromJson({
        ...eventDetailJson(),
        'state': 'released',
        'can': {'guests': false, 'seat': false, 'rearrange': false},
      });
      expect(detail.state, EventStates.released);
      expect(detail.can.guests || detail.can.seat || detail.can.rearrange, isFalse);
    });

    test('the plan document keeps keys the app does not know', () {
      final json = eventDetailJson();
      (json['plan'] as Map)['document'] = {
        ...banquetJson(),
        'future_key': {'x': 1},
      };
      final detail = EventDetailModel.fromJson(json);
      expect(PlanDocumentModel.toJson(detail.plan!.document)['future_key'], {'x': 1});
    });

    test('mutations answer something else: only a detail is used as one', () {
      expect(EventDetailModel.looksLikeDetail(eventDetailJson()), isTrue);
      expect(EventDetailModel.looksLikeDetail([
        {'id': 'g9', 'name': 'New'},
      ]), isFalse); // POST guests answers the created guests
      expect(EventDetailModel.looksLikeDetail({'id': 'g9', 'name': 'New', 'seat_id': null}), isFalse); // PATCH
      expect(EventDetailModel.looksLikeDetail(null), isFalse); // DELETE, 204
    });
  });

  test('guest drafts go out in the API names', () {
    expect(
      GuestModel.draftToJson(const GuestDraft(
        name: 'Ana',
        groupLabel: 'Family',
        tags: ['child'],
        allergyNote: null,
        rsvp: 'yes',
      )),
      {'name': 'Ana', 'group_label': 'Family', 'tags': ['child'], 'allergy_note': null, 'rsvp': 'yes'},
    );
    expect(GuestModel.draftToJson(const GuestDraft(name: 'Rui')), {'name': 'Rui', 'group_label': null, 'allergy_note': null});
  });

  test('GET /element-types', () {
    final type = ElementTypeModel.fromJson({
      'key': 'round-10',
      'label': 'Mesa redonda',
      'category': 'table',
      'kind': 'circle',
      'default_w': 180,
      'default_h': 180,
      'seat_rule': {'type': 'around', 'count': 10},
      'style': {'fill': '#FFFFFF', 'stroke': '#334155', 'stroke_width': 2},
      'icon': null,
      'defaults': {},
    });
    expect(type.key, 'round-10');
    expect(type.label, 'Mesa redonda');
    expect(type.layer, 'furniture');
    expect(type.defaultW, 180);
    expect(type.seatRule?.type, SeatRule.around);
    expect(type.seatRule?.count, 10);
    expect(type.fill, '#FFFFFF');
    expect(type.strokeWidth, 2);
    expect(type.icon, isNull);
    final row = ElementTypeModel.fromJson({
      'key': 'chairs',
      'label': 'Chairs',
      'category': 'row',
      'kind': 'rect',
      'default_w': 300,
      'default_h': 10,
      'seat_rule': {'type': 'row', 'spacing': 50},
      'style': null,
      'icon': 'M0 0h24v24H0z',
      'defaults': null,
    });
    expect(row.seatRule?.spacing, 50);
    expect(row.icon, 'M0 0h24v24H0z');
  });

  group('409s on PUT /events/{id}/plan', () {
    ApiFailure failure(Map<String, dynamic> body) {
      final e = ApiException.fromResponse(409, body);
      return ApiFailure(e.message, status: e.status, code: e.code, data: e.data, fieldErrors: e.fieldErrors);
    }

    test('unseat_required lists the guests who would lose a seat', () {
      final typed = PortalRepositoryImpl.typedPlanFailure(failure({
        'success': false,
        'message': 'Some guests lose their seats.',
        'code': 'unseat_required',
        'data': {
          'guests': [
            {'guest_id': 'g1', 'name': 'Ana', 'seat_id': 't1s1'},
          ],
        },
      }));
      expect(typed, isA<UnseatRequiredFailure>());
      final guests = (typed as UnseatRequiredFailure).guests;
      expect(guests.single.guestId, 'g1');
      expect(guests.single.name, 'Ana');
      expect(guests.single.seatId, 't1s1');
    });

    test('sold_seat names the seats', () {
      final typed = PortalRepositoryImpl.typedPlanFailure(failure({
        'success': false,
        'message': 'Sold seats cannot move.',
        'code': 'sold_seat',
        'data': {
          'seats': ['c5', 'c6'],
        },
      }));
      expect((typed as SoldSeatFailure).seatIds, ['c5', 'c6']);
    });

    test('a version conflict, with or without its code', () {
      for (final code in ['version_conflict', null]) {
        final typed = PortalRepositoryImpl.typedPlanFailure(failure({
          'success': false,
          'message': 'Someone else saved.',
          if (code != null) 'code': code,
          'data': {
            'version': 8,
            'updated_by': {'id': 'adm1', 'name': 'Carla'},
            'updated_at': '2027-01-01T10:00:00Z',
          },
        }));
        expect(typed, isA<PlanVersionConflictFailure>(), reason: '$code');
        expect((typed as PlanVersionConflictFailure).currentVersion, 8);
        expect(typed.updatedBy, 'Carla');
      }
    });

    test('released and no_plan pass through as they are', () {
      for (final code in ['released', 'no_plan', 'seat_taken']) {
        final typed = PortalRepositoryImpl.typedPlanFailure(failure({'message': 'No.', 'code': code}));
        expect(typed, isNot(isA<PlanVersionConflictFailure>()), reason: code);
        expect((typed as ApiFailure).code, code);
      }
    });
  });
}
