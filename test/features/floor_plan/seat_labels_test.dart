import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/floor_plan/data/models/plan_document_model.dart';
import 'package:starter_kit/features/floor_plan/domain/services/seat_labels.dart';

import '../../helpers/plans.dart';

void main() {
  group('SeatIndex', () {
    final index = SeatIndex.of(banquet());

    test('a table seat is named by its table, a row seat by itself', () {
      expect(index.labelOf('t1s3'), '1 · 3');
      expect(index.labelOf('t10s1'), '10 · 1');
      expect(index.labelOf('c12'), 'C12');
    });

    test('table 1 seat 10 never collides with table 10', () {
      // "10" is table 10's name, not a seat; "1 · 1" and "10 · 1" differ.
      expect(index.byLabel.containsKey('10'), isFalse);
      expect(index.byLabel['1 · 1'], 't1s1');
      expect(index.byLabel['10 · 1'], 't10s1');
    });

    test('an unknown id is shown as itself, null as empty', () {
      expect(index.labelOf('gone'), 'gone');
      expect(index.labelOf(null), '');
    });

    test('a label two seats share is marked ambiguous', () {
      final json = banquetJson();
      // A second "table 1".
      (json['elements'] as List).add({
        'id': 'dup',
        'kind': 'circle',
        'label': '1',
        'x': 100,
        'y': 100,
        'w': 100,
        'h': 100,
        'seats': [
          {'id': 'dups1', 'x': 0, 'y': -80, 'label': '1'},
        ],
      });
      final dup = SeatIndex.of(PlanDocumentModel.fromJson(json));
      expect(dup.byLabel.containsKey('1 · 1'), isTrue);
      expect(dup.byLabel['1 · 1'], isNull);
    });

    test('a seat without label is named by its id', () {
      final json = banquetJson();
      (json['elements'] as List).add({
        'id': 'bare',
        'kind': 'rect',
        'x': 100,
        'y': 100,
        'w': 50,
        'h': 50,
        'seats': [
          {'id': 'lonely', 'x': 0, 'y': 0},
        ],
      });
      expect(SeatIndex.of(PlanDocumentModel.fromJson(json)).labelOf('lonely'), 'lonely');
    });

    test('an empty plan has no seats', () {
      expect(SeatIndex.of(null).seats, isEmpty);
    });
  });

  group('normaliseSeatLabel', () {
    test('ignores case, spacing and the separator glyph', () {
      expect(normaliseSeatLabel(' 7·4 '), '7 · 4');
      expect(normaliseSeatLabel('7 • 4'), '7 · 4');
      expect(normaliseSeatLabel('c12'), 'C12');
      expect(normaliseSeatLabel('  7   ·    4'), '7 · 4');
    });
  });

  group('parseSeatInput', () {
    final index = SeatIndex.of(banquet());

    test('a single label', () {
      final parsed = parseSeatInput('c3', index);
      expect(parsed.ids, ['c3']);
      expect(parsed.isSingleSeat, isTrue);
    });

    test('a table seat typed without spaces', () {
      expect(parseSeatInput('1·2', index).ids, ['t1s2']);
      expect(parseSeatInput('7 • 2', index).ids, ['t7s2']);
    });

    test('ranges with and without the prefix repeated', () {
      expect(parseSeatInput('C1-C4', index).ids, ['c1', 'c2', 'c3', 'c4']);
      expect(parseSeatInput('C10-12', index).ids, ['c10', 'c11', 'c12']);
      expect(parseSeatInput('1 · 1-1 · 3', index).ids, ['t1s1', 't1s2', 't1s3']);
    });

    test('a reversed range is the same range', () {
      expect(parseSeatInput('C3-C1', index).ids, ['c1', 'c2', 'c3']);
    });

    test('lists, de-duplicated, in typed order', () {
      final parsed = parseSeatInput('C2, c2; 10·2\nC1', index);
      expect(parsed.ids, ['c2', 't10s2', 'c1']);
      expect(parsed.isSingleSeat, isFalse);
    });

    test('unknown labels and range members are reported', () {
      final parsed = parseSeatInput('Z9, C11-C14', index);
      expect(parsed.ids, ['c11', 'c12']);
      expect(parsed.unknown, ['Z9', 'C13', 'C14']);
    });

    test('a range with two different prefixes is unknown', () {
      expect(parseSeatInput('C1-D4', index).unknown, ['C1-D4']);
    });

    test('a range longer than 500 is refused whole', () {
      expect(parseSeatInput('C1-C900', index).unknown, ['C1-C900']);
    });

    test('a bare table number is not a seat', () {
      final parsed = parseSeatInput('10', index);
      expect(parsed.ids, isEmpty);
      expect(parsed.unknown, ['10']);
    });

    test('an ambiguous label is reported, not guessed', () {
      final json = banquetJson();
      (json['elements'] as List).add({
        'id': 'row2',
        'kind': 'rect',
        'x': 1000,
        'y': 1200,
        'w': 100,
        'h': 10,
        'props': {'row_label': 'C'},
        'seats': [
          {'id': 'other-c1', 'x': 0, 'y': 0, 'label': 'C1'},
        ],
      });
      final dup = SeatIndex.of(PlanDocumentModel.fromJson(json));
      final parsed = parseSeatInput('C1', dup);
      expect(parsed.ids, isEmpty);
      expect(parsed.ambiguous, ['C1']);
      expect(parseSeatInput('C1-C2', dup).ambiguous, ['C1']);
    });

    test('empty input parses to nothing', () {
      final parsed = parseSeatInput(' , ;\n', index);
      expect(parsed.ids, isEmpty);
      expect(parsed.unknown, isEmpty);
      expect(parsed.isSingleSeat, isFalse);
    });
  });
}
