import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/portal/data/models/menu_models.dart';
import 'package:starter_kit/features/portal/data/models/payment_models.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/payment_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';

import '../../helpers/portal_fixtures.dart';

void main() {
  group('charges (root docs/31 §4.4)', () {
    test('reads the list, each charge and the totals, amounts kept as written', () {
      final view = PaymentModels.chargesFromJson(chargesJson());
      expect(view.simulated, isTrue);
      expect(view.currency, 'EUR');
      expect(view.charges.map((c) => c.id), ['c1', 'c2', 'c3']);

      final deposit = view.charges.first;
      expect(deposit.description, 'Deposit');
      expect(deposit.amount, '500.00');
      expect(deposit.dueOn, '2027-01-10');
      expect(deposit.isPending, isTrue);
      expect(deposit.overdue, isTrue);

      final fee = view.charges.last;
      expect(fee.isPaid, isTrue);
      expect(fee.paidVia, ChargeVia.manual);
      expect(fee.reference, 'TRF-889');
      expect(fee.paidAt, '2026-12-01T10:00:00Z');

      expect(
          view.totals, const ChargeTotals(total: '2100.00', paid: '100.00', outstanding: '2000.00', overdue: '500.00'));
    });

    test('a charge without its own currency takes the list\'s; missing fields have safe defaults', () {
      final view = PaymentModels.chargesFromJson({
        'currency': 'BRL',
        'charges': [
          {'id': 'x', 'description': 'Deposit', 'amount': '10.00'},
        ],
      });
      final charge = view.charges.single;
      expect(charge.currency, 'BRL');
      expect(charge.state, ChargeStates.pending);
      expect(charge.overdue, isFalse);
      expect(charge.dueOn, isNull);
      expect(view.simulated, isTrue, reason: 'the only provider is the simulation');
      expect(view.totals, const ChargeTotals());
    });

    test('a payment result: the outcome, why, the charge and the new totals', () {
      final declined = PaymentModels.resultFromJson({
        'outcome': 'declined',
        'reason': 'simulated_decline',
        'charge': chargeJson('c2', 'Balance', '1500.00'),
        'totals': {'total': '2100.00', 'paid': '100.00', 'outstanding': '2000.00', 'overdue': '0.00'},
      });
      expect(declined.succeeded, isFalse);
      expect(declined.reason, 'simulated_decline');
      expect(declined.charge.isPending, isTrue);

      final paid = PaymentModels.resultFromJson({
        'outcome': 'succeeded',
        'charge':
            chargeJson('c2', 'Balance', '1500.00', state: 'paid', paidVia: 'portal', reference: 'SIM-AB12CD34EF56'),
        'totals': {'total': '2100.00', 'paid': '1600.00', 'outstanding': '500.00', 'overdue': '500.00'},
      });
      expect(paid.succeeded, isTrue);
      expect(paid.charge.reference, 'SIM-AB12CD34EF56');
      expect(paid.totals.paid, '1600.00');
    });

    test('withCharge puts the answered charge in place and takes the new totals', () {
      final view = PaymentModels.chargesFromJson(chargesJson());
      const paid = Charge(id: 'c2', description: 'Balance', amount: '1500.00', state: ChargeStates.paid);
      const totals = ChargeTotals(total: '2100.00', paid: '1600.00', outstanding: '500.00', overdue: '500.00');
      final next = view.withCharge(paid, totals);
      expect(next.charges.map((c) => c.state), ['pending', 'paid', 'paid']);
      expect(next.charges.map((c) => c.id), ['c1', 'c2', 'c3'], reason: 'the order is the server\'s');
      expect(next.totals, totals);
    });
  });

  group('the payments module (root docs/31 §4.3)', () {
    test('is a tab after the menu; a released event has it read-only', () {
      final detail =
          EventDetailModel.fromJson(eventDetailJson(modules: modulesJson(payments: true, paymentsEditable: false)));
      expect(detail.tabs.map((t) => t.type), ['plan', 'guests', 'seating', 'menu', 'payments']);
      expect(detail.canEdit(PortalModuleTypes.payments), isFalse);
    });
  });

  group('dish photos (root docs/31 §3)', () {
    test('each option carries its photos in order; none is an empty list', () {
      final view = EventMenuModel.fromJson(menuViewJson());
      final veal = view.menuById('m1')!.groupById('g_main')!.optionById('o_veal')!;
      expect(veal.photos.map((p) => p.id), ['ph1', 'ph2']);
      expect(veal.photos.first.url, endsWith('/storage/dishes/veal-1.jpg'));
      final soup = view.menuById('m1')!.groupById('g_st')!.optionById('o_soup')!;
      expect(soup.photos, isEmpty);
    });

    test('a photo without a url is skipped', () {
      final json = menuViewJson();
      final option = ((json['menus'] as List).first['groups'] as List).first['options'][0] as Map<String, dynamic>;
      option['photos'] = [
        {'id': 'a'},
        {'id': 'b', 'url': 'https://cdn.test/b.jpg'},
      ];
      final view = EventMenuModel.fromJson(json);
      expect(view.menus.first.groups.first.options.first.photos.map((p) => p.id), ['b']);
    });
  });
}
