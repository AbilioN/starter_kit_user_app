import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/floor_plan/data/models/plan_document_model.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/floor_plan/domain/services/plan_geometry.dart';

import '../../helpers/plans.dart';

PlanElement _element(Map<String, dynamic> json) =>
    PlanDocumentModel.fromJson({
      'bounds': {'w': 2000, 'h': 1500},
      'elements': [json],
    }).elements.single;

void main() {
  const p = PlanPoint.new;

  group('rotate', () {
    test('turns clockwise on a y-down canvas', () {
      final r = PlanGeometry.rotate(p(10, 0), 90);
      expect(r.x, closeTo(0, 1e-9));
      expect(r.y, closeTo(10, 1e-9));
    });

    test('toLocal undoes toDocument', () {
      final e = _element({'id': 'a', 'kind': 'rect', 'x': 100, 'y': 200, 'w': 50, 'h': 20, 'rotation': 33});
      final doc = PlanGeometry.toDocument(e, p(12, -7));
      final back = PlanGeometry.toLocal(e, doc);
      expect(back.x, closeTo(12, 1e-9));
      expect(back.y, closeTo(-7, 1e-9));
    });
  });

  group('seatCentre', () {
    test('rotates the chair with its table', () {
      final doc = banquet();
      final t7 = doc.elementById('t7')!;
      final c1 = PlanGeometry.seatCentre(t7, t7.seats[0]);
      expect(c1.x, closeTo(1575, 1e-9));
      expect(c1.y, closeTo(450, 1e-9));
      final c2 = PlanGeometry.seatCentre(t7, t7.seats[1]);
      expect(c2.x, closeTo(1425, 1e-9));
      expect(c2.y, closeTo(350, 1e-9));
    });
  });

  group('contains', () {
    test('a rotated rectangle covers its turned footprint, not its original one', () {
      final t7 = banquet().elementById('t7')!; // 200 x 80, turned 90°
      expect(PlanGeometry.contains(t7, p(1500, 490)), isTrue);
      expect(PlanGeometry.contains(t7, p(1590, 400)), isFalse);
    });

    test('a circle answers for the disc, not its box corners', () {
      final t1 = banquet().elementById('t1')!; // centre 300,300, diameter 150
      expect(PlanGeometry.contains(t1, p(300, 370)), isTrue);
      expect(PlanGeometry.contains(t1, p(370, 370)), isFalse);
    });

    test('a rotated ellipse', () {
      final e = _element({'id': 'e', 'kind': 'ellipse', 'x': 0, 'y': 0, 'w': 200, 'h': 50, 'rotation': 90});
      expect(PlanGeometry.contains(e, p(0, 90)), isTrue);
      expect(PlanGeometry.contains(e, p(90, 0)), isFalse);
    });

    test('a polygon by ray casting', () {
      final e = _element({
        'id': 'zone',
        'kind': 'polygon',
        'x': 500,
        'y': 500,
        'w': 200,
        'h': 200,
        'points': [
          [-100, -100],
          [100, -100],
          [-100, 100],
        ],
      });
      expect(PlanGeometry.contains(e, p(450, 450)), isTrue);
      expect(PlanGeometry.contains(e, p(580, 580)), isFalse);
    });

    test('a polyline within its thickness, at least a finger wide', () {
      final wall = _element({
        'id': 'w',
        'kind': 'polyline',
        'x': 0,
        'y': 0,
        'w': 400,
        'h': 4,
        'thickness': 4,
        'points': [
          [-200, 0],
          [200, 0],
        ],
      });
      expect(PlanGeometry.contains(wall, p(0, 9)), isTrue); // thin, but 20 cm reach
      expect(PlanGeometry.contains(wall, p(0, 11)), isFalse);
      expect(PlanGeometry.contains(wall, p(215, 0)), isFalse);
    });

    test('an unknown kind answers for its box', () {
      final e = _element({'id': 'x', 'kind': 'hologram', 'x': 0, 'y': 0, 'w': 100, 'h': 100});
      expect(PlanGeometry.contains(e, p(49, -49)), isTrue);
    });
  });

  group('elementAt', () {
    test('picks the topmost furniture and ignores structure', () {
      final doc = PlanDocumentModel.fromJson({
        'bounds': {'w': 1000, 'h': 1000},
        'elements': [
          {'id': 'floor', 'kind': 'rect', 'layer': 'structure', 'x': 500, 'y': 500, 'w': 1000, 'h': 1000},
          {'id': 'under', 'kind': 'rect', 'layer': 'furniture', 'x': 500, 'y': 500, 'w': 200, 'h': 200},
          {'id': 'over', 'kind': 'rect', 'layer': 'furniture', 'x': 550, 'y': 500, 'w': 200, 'h': 200},
          {'id': 'note', 'kind': 'text', 'layer': 'annotation', 'x': 100, 'y': 100, 'w': 100, 'h': 40},
        ],
      });
      expect(PlanGeometry.elementAt(doc, p(500, 500))?.id, 'over');
      expect(PlanGeometry.elementAt(doc, p(420, 500))?.id, 'under');
      expect(PlanGeometry.elementAt(doc, p(100, 100))?.id, 'note');
      expect(PlanGeometry.elementAt(doc, p(900, 900)), isNull);
    });
  });

  group('seatAt', () {
    final doc = banquet();

    test('finds a chair of a rotated table where it is drawn', () {
      final hit = PlanGeometry.seatAt(doc, p(1572, 455));
      expect(hit?.seat.id, 't7s1');
      expect(hit?.element.id, 't7');
      // Where the chair would be if the table were not turned: nothing.
      expect(PlanGeometry.seatAt(doc, p(1550, 325)), isNull);
    });

    test('takes the nearest seat within reach', () {
      // Row C seats are 50 cm apart from x=725.
      expect(PlanGeometry.seatAt(doc, p(778, 1000), radius: 40)?.seat.id, 'c2');
    });

    test('a wider reach finds a seat a small radius would miss', () {
      expect(PlanGeometry.seatAt(doc, p(700, 160)), isNull);
      expect(PlanGeometry.seatAt(doc, p(700, 160), radius: 40)?.seat.id, 't10s1');
    });
  });

  group('elementBounds', () {
    test('a turned rectangle swaps its extents', () {
      final box = PlanGeometry.elementBounds(banquet().elementById('t7')!);
      expect(box.minX, closeTo(1460, 1e-9));
      expect(box.maxX, closeTo(1540, 1e-9));
      expect(box.minY, closeTo(300, 1e-9));
      expect(box.maxY, closeTo(500, 1e-9));
    });
  });

  group('normaliseRotation', () {
    test('wraps into [0, 360) to one decimal, halves up', () {
      expect(PlanGeometry.normaliseRotation(-15), 345);
      expect(PlanGeometry.normaliseRotation(375), 15);
      expect(PlanGeometry.normaliseRotation(359.96), 0);
      expect(PlanGeometry.normaliseRotation(12.25), 12.3);
      expect(PlanGeometry.round1(-0.25), -0.2);
    });
  });
}
