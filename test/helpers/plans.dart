import 'package:starter_kit/features/floor_plan/data/models/plan_document_model.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';

/// A small banquet: table 1 (round, 4 chairs), table 10 (2 chairs), a row C
/// of 12, and a rotated rectangular table 7.
Map<String, dynamic> banquetJson() => {
      'schema': 1,
      'unit': 'cm',
      'bounds': {'w': 2000, 'h': 1500},
      'icons': <String, String>{},
      'elements': [
        {
          'id': 't1',
          'kind': 'circle',
          'layer': 'furniture',
          'label': '1',
          'x': 300,
          'y': 300,
          'w': 150,
          'h': 150,
          'rotation': 0,
          'props': {'table_number': 1},
          'seats': [
            for (var i = 1; i <= 4; i++) {'id': 't1s$i', 'x': 0, 'y': -110, 'label': '$i'},
          ],
        },
        {
          'id': 't10',
          'kind': 'circle',
          'layer': 'furniture',
          'label': '10',
          'x': 700,
          'y': 300,
          'w': 150,
          'h': 150,
          'rotation': 0,
          'seats': [
            {'id': 't10s1', 'x': 0, 'y': -110, 'label': '1'},
            {'id': 't10s2', 'x': 0, 'y': 110, 'label': '2'},
          ],
        },
        {
          'id': 'rowC',
          'kind': 'rect',
          'layer': 'furniture',
          'label': 'C',
          'x': 1000,
          'y': 1000,
          'w': 600,
          'h': 10,
          'rotation': 0,
          'props': {'row_label': 'C'},
          'seats': [
            for (var i = 1; i <= 12; i++) {'id': 'c$i', 'x': -275 + (i - 1) * 50, 'y': 0, 'label': 'C$i'},
          ],
        },
        {
          'id': 't7',
          'kind': 'rect',
          'layer': 'furniture',
          'label': '7',
          'x': 1500,
          'y': 400,
          'w': 200,
          'h': 80,
          'rotation': 90,
          'seats': [
            {'id': 't7s1', 'x': 50, 'y': -75, 'label': '1'},
            {'id': 't7s2', 'x': -50, 'y': 75, 'label': '2'},
          ],
        },
      ],
    };

PlanDocument banquet() => PlanDocumentModel.fromJson(banquetJson());
