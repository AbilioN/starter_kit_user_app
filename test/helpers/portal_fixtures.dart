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

/// The modules a menu-enabled event answers with (root docs/30 §3.3).
List<Map<String, dynamic>> modulesJson({bool menu = true, bool payments = false, bool paymentsEditable = true}) => [
      {'type': 'plan', 'editable': true},
      {'type': 'guests', 'editable': true},
      {'type': 'seating', 'editable': true},
      if (menu) {'type': 'menu', 'editable': true, 'state': 'draft', 'closes_at': '2027-05-14T16:00:00+01:00'},
      if (payments) {'type': 'payments', 'editable': paymentsEditable},
    ];

/// The event detail; [modules] null leaves `modules` out, as a server older
/// than docs/30 does.
Map<String, dynamic> eventDetailJson({List<Map<String, dynamic>>? modules}) => {
      ...eventRow(),
      if (modules != null) 'modules': modules,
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

/// The menu view (root docs/30 §4.8): two adult menus and a children's one;
/// Classic chosen with one starter and two mains (a per-guest course, so
/// each guest gets one of them).
Map<String, dynamic> menuViewJson({
  String state = 'draft',
  bool editable = true,
  bool locked = false,
  int version = 3,
  bool withChild = false,
}) =>
    {
      'state': state,
      'version': version,
      'editable': editable,
      'closes_at': '2027-05-14T16:00:00+01:00',
      'locked': locked,
      'submitted_at': state == 'draft' ? null : '2027-04-01T10:00:00+01:00',
      'approved_at': state == 'approved' ? '2027-04-02T10:00:00+01:00' : null,
      'currency': 'EUR',
      'menus': [
        {
          'id': 'm1',
          'name': 'Classic',
          'description': 'Our signature menu, served at the table.',
          'photo_url': 'http://localhost:8006/storage/menus/e2e/classic.jpg',
          'price_per_person': '85.00',
          'for_children': false,
          'groups': [
            {
              'id': 'g_st',
              'name': 'Starters',
              'min_choices': 1,
              'max_choices': 2,
              'per_guest': false,
              'options': [
                {
                  'id': 'o_soup',
                  'name': 'Soup',
                  'description': 'Seasonal vegetables.',
                  'tags': ['vegan'],
                  'allergens': ['celery'],
                  'extra_price': null
                },
                {
                  'id': 'o_salad',
                  'name': 'Salad',
                  'description': null,
                  'tags': ['vegetarian'],
                  'allergens': ['mustard', 'eggs'],
                  'extra_price': null
                },
                {
                  'id': 'o_ham',
                  'name': 'Cured ham',
                  'description': null,
                  'tags': [],
                  'allergens': [],
                  'extra_price': null
                },
              ],
            },
            {
              'id': 'g_main',
              'name': 'Main course',
              'min_choices': 1,
              'max_choices': 2,
              'per_guest': true,
              'options': [
                {
                  'id': 'o_veal',
                  'name': 'Veal',
                  'description': null,
                  'tags': [],
                  'allergens': ['milk'],
                  'extra_price': null,
                  'photos': [
                    {'id': 'ph1', 'url': 'http://localhost:8006/storage/dishes/veal-1.jpg'},
                    {'id': 'ph2', 'url': 'http://localhost:8006/storage/dishes/veal-2.jpg'},
                  ],
                },
                {
                  'id': 'o_fish',
                  'name': 'Sea bass',
                  'description': null,
                  'tags': [],
                  'allergens': ['fish'],
                  'extra_price': null
                },
                {
                  'id': 'o_risotto',
                  'name': 'Mushroom risotto',
                  'description': null,
                  'tags': ['vegetarian', 'gluten_free'],
                  'allergens': ['milk'],
                  'extra_price': '5.00',
                },
              ],
            },
          ],
        },
        {
          'id': 'm2',
          'name': 'Garden',
          'description': 'Plants only.',
          'photo_url': null,
          'price_per_person': '70.00',
          'for_children': false,
          'groups': [
            {
              'id': 'g2_main',
              'name': 'Main course',
              'min_choices': 1,
              'max_choices': 1,
              'per_guest': true,
              'options': [
                {
                  'id': 'o_curry',
                  'name': 'Curry',
                  'description': null,
                  'tags': ['vegan'],
                  'allergens': [],
                  'extra_price': null
                },
              ],
            },
          ],
        },
        {
          'id': 'mk',
          'name': 'Little ones',
          'description': null,
          'photo_url': null,
          'price_per_person': '30.00',
          'for_children': true,
          'groups': [
            {
              'id': 'g_kid',
              'name': 'Main course',
              'min_choices': 1,
              'max_choices': 1,
              'per_guest': false,
              'options': [
                {
                  'id': 'o_pasta',
                  'name': 'Pasta',
                  'description': null,
                  'tags': ['vegetarian'],
                  'allergens': ['gluten'],
                  'extra_price': null
                },
              ],
            },
          ],
        },
      ],
      'selection': {
        'menu_id': 'm1',
        'child_menu_id': null,
        'options': {
          'g_st': ['o_soup'],
          'g_main': ['o_veal', 'o_fish'],
        },
      },
      'guests': [
        {
          'guest_id': 'g1',
          'name': 'Ana',
          'child': false,
          'menu_id': 'm1',
          'dishes': {
            'g_main': {'option_id': 'o_veal', 'suggested': true},
          },
        },
        {
          'guest_id': 'g2',
          'name': 'Rui',
          'child': false,
          'menu_id': 'm1',
          'dishes': {
            'g_main': {'option_id': 'o_fish', 'suggested': false},
          },
        },
        if (withChild)
          {
            'guest_id': 'g4',
            'name': 'Leo',
            'child': true,
            'menu_id': 'm1',
            'dishes': {
              'g_main': {'option_id': 'o_veal', 'suggested': true},
            }
          },
      ],
      'summary': {
        'adults': 2,
        'children': withChild ? 1 : 0,
        'plates': [
          {'menu_id': 'm1', 'group_id': 'g_st', 'option_id': 'o_soup', 'name': 'Soup', 'count': 2},
          {'menu_id': 'm1', 'group_id': 'g_main', 'option_id': 'o_veal', 'name': 'Veal', 'count': 1},
          {'menu_id': 'm1', 'group_id': 'g_main', 'option_id': 'o_fish', 'name': 'Sea bass', 'count': 1},
        ],
        'estimated_total': '170.00',
      },
    };

/// An event's charges (root docs/31 §4.4): an overdue deposit, a pending
/// balance and a fee the business marked paid by hand.
Map<String, dynamic> chargesJson() => {
      'simulated': true,
      'currency': 'EUR',
      'charges': [
        chargeJson('c1', 'Deposit', '500.00', dueOn: '2027-01-10', overdue: true),
        chargeJson('c2', 'Balance', '1500.00', dueOn: '2027-05-01'),
        chargeJson(
          'c3',
          'Booking fee',
          '100.00',
          state: 'paid',
          paidAt: '2026-12-01T10:00:00Z',
          paidVia: 'manual',
          reference: 'TRF-889',
        ),
      ],
      'totals': {'total': '2100.00', 'paid': '100.00', 'outstanding': '2000.00', 'overdue': '500.00'},
    };

Map<String, dynamic> chargeJson(
  String id,
  String description,
  String amount, {
  String? dueOn,
  String state = 'pending',
  bool overdue = false,
  String? paidAt,
  String? paidVia,
  String? reference,
}) =>
    {
      'id': id,
      'description': description,
      'amount': amount,
      'currency': 'EUR',
      'due_on': dueOn,
      'state': state,
      'overdue': overdue,
      'paid_at': paidAt,
      'paid_via': paidVia,
      'reference': reference,
    };

/// A proposal row of `GET /proposals` (root docs/32 §5.2).
Map<String, dynamic> proposalRow({String id = 'pr1', String state = 'sent', int version = 1}) => {
      'id': id,
      'number': 'P-2026-0007',
      'version': version,
      'title': 'Wedding of Ana & Rui',
      'state': state,
      'total': '4305.00',
      'currency': 'EUR',
      'valid_until': '2027-01-15',
      'sent_at': '2026-12-12T10:00:00Z',
      'accepted_at': state == 'accepted' ? '2026-12-13T09:30:00Z' : null,
    };

/// `GET /proposals/{id}`: a space, a menu per guest, an extra and a
/// discount, with tax; a deposit and a balance.
Map<String, dynamic> proposalJson({String state = 'sent', bool canAccept = true, bool canDecline = true}) => {
      ...proposalRow(state: state),
      'lines': [
        {'kind': 'space', 'description': 'Grand hall', 'quantity': '1.00', 'unit_price': '1500.00', 'total': '1500.00'},
        {'kind': 'menu', 'description': 'Classic menu', 'quantity': '20.00', 'unit_price': '85.00', 'total': '1700.00'},
        {'kind': 'extra', 'description': 'Gold chairs', 'quantity': '20.00', 'unit_price': '2.50', 'total': '50.00'},
        {
          'kind': 'discount',
          'description': 'Winter discount',
          'quantity': '1.00',
          'unit_price': '-250.00',
          'total': '-250.00'
        },
      ],
      'subtotal': '3250.00',
      'discount_total': '250.00',
      'tax_rate': '23.00',
      'tax_total': '690.00',
      'event': {'space': 'Grand hall', 'starts_on': '2027-05-14', 'ends_on': '2027-05-14', 'guests_estimate': 20},
      'schedule': [
        {'description': 'Deposit', 'amount': '1291.50', 'due_on': '2026-12-20'},
        {'description': 'Balance', 'amount': '3013.50', 'due_on': '2027-05-07'},
      ],
      'terms': 'The booking is confirmed by the deposit.\n\nCancellations within 30 days are not refunded.',
      'pdf_url': 'http://crm.test/api/portal/v1/proposals/pr1/pdf',
      'pdf_sha256': 'a3f1c2',
      'signed_pdf_url': state == 'accepted' ? 'http://crm.test/api/portal/v1/proposals/pr1/signed-pdf' : null,
      'acceptance': state == 'accepted'
          ? {'signer_name': 'Ana Lima', 'via': 'portal', 'accepted_at': '2026-12-13T09:30:00Z'}
          : null,
      'can': {'accept': state == 'sent' && canAccept, 'decline': state == 'sent' && canDecline},
      'decline_reason': state == 'declined' ? 'We chose another date.' : null,
    };

/// `GET /me` (root docs/29 §5.4).
Map<String, dynamic> meJson() => {
      'name': 'Ana Lima',
      'email': 'ana@example.test',
      'locale': 'en',
      'contact': {'id': 'c1', 'name': 'Ana Lima'},
      'business': {'name': 'Acme Events', 'logo_url': null, 'primary_color': '#0EA5E9'},
    };
