import 'plans.dart';

/// A confirmed event in the shapes the CRM's portal API sends.
Map<String, dynamic> eventRow() => {
      'id': '9b1d7c1e-0000-4000-8000-000000000001',
      'title': 'Ana & Rui',
      'resource': {'name': 'Sea Hall'},
      'starts_at': '2027-06-12T16:00:00+01:00',
      'ends_at': '2027-06-13T02:00:00+01:00',
      'state': 'confirmed',
      'hold_expires_at': null,
      'capacity_seated': 120,
      'guest_count': 3,
      'seated_count': 1,
    };

Map<String, dynamic> eventDetailJson() => {
      ...eventRow(),
      'can': {'guests': true, 'seat': true, 'rearrange': true},
      'structure': {
        'version': 4,
        'document': {
          'schema': 1,
          'unit': 'cm',
          'bounds': {'w': 2000, 'h': 1500},
          'icons': {},
          'elements': [
            {
              'id': 'wall1',
              'kind': 'polyline',
              'layer': 'structure',
              'x': 1000,
              'y': 10,
              'w': 2000,
              'h': 20,
              'rotation': 0,
              'thickness': 20,
              'points': [
                [-1000, 0],
                [1000, 0],
              ],
            },
          ],
        },
      },
      'plan': {
        'version': 7,
        'structure_version': 4,
        'document': banquetJson(),
        'summary': {'seats': 20},
        'extras_total': '0.00',
        'currency': 'EUR',
        'sells_seats': false,
      },
      'seats': {
        't1s1': {'guest_id': 'g1', 'guest_name': 'Ana'},
        'c5': {'taken': true},
      },
      'guests': [
        {
          'id': 'g1',
          'name': 'Ana',
          'group_label': 'Family',
          'tags': ['vegetarian', 'accessible_seat'],
          'allergy_note': 'Peanuts',
          'rsvp': 'yes',
          'seat_id': 't1s1',
        },
        {'id': 'g2', 'name': 'Rui', 'group_label': null, 'tags': [], 'allergy_note': null, 'rsvp': 'pending', 'seat_id': null},
        {'id': 'g3', 'name': 'Bia', 'group_label': 'Friends', 'tags': ['child'], 'allergy_note': null, 'rsvp': 'no', 'seat_id': null},
      ],
    };

