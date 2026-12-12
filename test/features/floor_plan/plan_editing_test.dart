import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/floor_plan/data/models/plan_document_model.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/element_type.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/floor_plan/domain/services/plan_editing.dart';

import '../../helpers/plans.dart';

const _round = ElementType(
  key: 'round-8',
  label: 'Round table',
  category: 'table',
  kind: 'circle',
  defaultW: 150,
  defaultH: 150,
  seatRule: SeatRule(type: SeatRule.around, count: 4),
  fill: '#FFFFFF',
  icon: 'M0 0h24v24H0z',
);

const _banquet = ElementType(
  key: 'banquet',
  label: 'Banquet table',
  category: 'table',
  kind: 'rect',
  defaultW: 180,
  defaultH: 80,
  seatRule: SeatRule(type: SeatRule.sides, spacing: 60, ends: true),
);

const _row = ElementType(
  key: 'chair-row',
  label: 'Row of chairs',
  category: 'row',
  kind: 'rect',
  defaultW: 300,
  defaultH: 10,
  seatRule: SeatRule(type: SeatRule.row, spacing: 50),
);

const _wall = ElementType(key: 'partition', label: 'Partition', category: 'structure', kind: 'polyline', defaultW: 300, defaultH: 20);

void main() {
  group('move / rotate / delete', () {
    test('moves by a delta, rounded to a millimetre', () {
      final doc = PlanEditing.move(banquet(), 't1', 10.04, -5.06);
      final t1 = doc.elementById('t1')!;
      expect(t1.x, 310);
      expect(t1.y, 294.9);
    });

    test('keeps the centre inside the room, as the server requires', () {
      final doc = PlanEditing.move(banquet(), 't1', -5000, 5000);
      final t1 = doc.elementById('t1')!;
      expect(t1.x, 0);
      expect(t1.y, 1500);
    });

    test('does not change the original document', () {
      final original = banquet();
      PlanEditing.move(original, 't1', 100, 0);
      expect(original.elementById('t1')!.x, 300);
    });

    test('rotates and wraps, seats turning with the element', () {
      final doc = PlanEditing.rotate(banquet(), 't7', -100);
      expect(doc.elementById('t7')!.rotation, 350);
      expect(doc.elementById('t7')!.seats.first.x, 50); // seats stay relative
    });

    test('deletes one element and keeps the rest', () {
      final doc = PlanEditing.delete(banquet(), 't10');
      expect(doc.elementById('t10'), isNull);
      expect(doc.elements, hasLength(3));
    });
  });

  group('seat rules (docs/28 §15.2)', () {
    test('around: N seats from the top, clockwise', () {
      final spots = PlanEditing.seatSpots(const SeatRule(type: SeatRule.around, count: 4), 150, 150);
      expect(spots.map((s) => [s.x, s.y, s.rotation]).toList(), [
        [0, -110, 0],
        [110, 0, 90],
        [0, 110, 180],
        [-110, 0, 270],
      ]);
    });

    test('sides with ends: top left to right, right end, bottom back, left end', () {
      final spots = PlanEditing.seatSpots(const SeatRule(type: SeatRule.sides, spacing: 60, ends: true), 180, 80);
      expect(spots.map((s) => [s.x, s.y]).toList(), [
        [-60, -75],
        [0, -75],
        [60, -75],
        [125, 0],
        [60, 75],
        [0, 75],
        [-60, 75],
        [-125, 0],
      ]);
    });

    test('row: floor(w / spacing) seats centred along the width', () {
      final spots = PlanEditing.seatSpots(const SeatRule(type: SeatRule.row, spacing: 50), 320, 10);
      expect(spots.map((s) => s.x).toList(), [-125, -75, -25, 25, 75, 125]);
    });

    test('single: one seat at the centre; an unknown rule: none', () {
      expect(PlanEditing.seatSpots(const SeatRule(type: SeatRule.single), 50, 50), hasLength(1));
      expect(PlanEditing.seatSpots(const SeatRule(type: 'spiral'), 50, 50), isEmpty);
    });
  });

  group('add', () {
    test('a table gets the next number, its seats and its icon', () {
      final (doc, id) = PlanEditing.add(banquet(), _round, const PlanPoint(1000.04, 500), random: math.Random(1));
      final table = doc.elementById(id)!;
      expect(RegExp(r'^[A-Za-z0-9_-]{1,40}$').hasMatch(id), isTrue);
      expect(table.label, '2'); // t1 carries table_number 1
      expect(table.props['table_number'], 2);
      expect(table.x, 1000);
      expect(table.type, 'round-8');
      expect(table.seats.map((s) => s.id), ['$id.s1', '$id.s2', '$id.s3', '$id.s4']);
      expect(table.seats.map((s) => s.label), ['1', '2', '3', '4']);
      expect(doc.icons['round-8'], 'M0 0h24v24H0z');
      expect(table.style?.icon, 'round-8');
      expect(doc.elements.last.id, id, reason: 'added on top');
    });

    test('sides seating on a banquet table', () {
      final (doc, id) = PlanEditing.add(PlanDocument.empty, _banquet, const PlanPoint(100, 100));
      expect(doc.elementById(id)!.seats, hasLength(8));
      expect(doc.elementById(id)!.label, '1');
    });

    test('a row is lettered after the rows already there', () {
      final types = {'chair-row': _row};
      final (doc, id) = PlanEditing.add(banquet(), _row, const PlanPoint(500, 1200), typesByKey: types);
      final row = doc.elementById(id)!;
      expect(row.props['row_label'], 'B'); // row C is the first row
      expect(row.seats.first.label, 'B1');
      expect(row.seats, hasLength(6));
    });

    test('a polyline gets two points and a thickness', () {
      final (doc, id) = PlanEditing.add(PlanDocument.empty, _wall, const PlanPoint(100, 100));
      final wall = doc.elementById(id)!;
      expect(wall.thickness, 20);
      expect(wall.h, 20);
      expect(wall.points, [const PlanPoint(-150, 0), const PlanPoint(150, 0)]);
    });

    test('dropped outside the room, it lands on the edge', () {
      final (doc, id) = PlanEditing.add(PlanDocument.empty, _round, const PlanPoint(-50, 99999));
      final table = doc.elementById(id)!;
      expect(table.x, 0);
      expect(table.y, PlanDocument.empty.boundsH);
    });

    test('ids never repeat', () {
      final ids = <String>{};
      for (var i = 0; i < 200; i++) {
        ids.add(PlanEditing.newElementId(ids));
      }
      expect(ids, hasLength(200));
    });

    test('survives a JSON round trip', () {
      final (doc, _) = PlanEditing.add(banquet(), _round, const PlanPoint(1000, 500));
      final again = PlanDocumentModel.fromJson(PlanDocumentModel.toJson(doc));
      expect(again.elements, hasLength(doc.elements.length));
      expect(again.seatCount, doc.seatCount);
      expect(again.icons, doc.icons);
    });
  });

  test('row letters run A…Z, AA, AB', () {
    expect(PlanEditing.rowLetter(0), 'A');
    expect(PlanEditing.rowLetter(25), 'Z');
    expect(PlanEditing.rowLetter(26), 'AA');
    expect(PlanEditing.rowLetter(27), 'AB');
  });
}
