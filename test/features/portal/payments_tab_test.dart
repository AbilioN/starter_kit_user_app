import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/event_bloc.dart';
import 'package:starter_kit/features/portal/presentation/bloc/plan_edit_cubit.dart';
import 'package:starter_kit/features/portal/presentation/pages/event_page.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_blocs.dart';
import '../../helpers/portal_fixtures.dart';

void main() {
  late FakePortalRepository repository;

  setUp(() {
    repository = FakePortalRepository()
      ..detail = EventDetailModel.fromJson(eventDetailJson(modules: modulesJson(payments: true)));
  });

  Widget page({Locale locale = const Locale('en')}) => testApp(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => eventBloc(repository)..add(const EventLoadRequested())),
            BlocProvider(
                create: (_) => PlanEditCubit(getElementTypes: GetElementTypesUseCase(repository), tenant: 'acme')),
            BlocProvider(create: (_) => menuCubit(repository)),
            BlocProvider(create: (_) => paymentsCubit(repository)),
          ],
          child: EventView(event: EventDetailModel.fromJson(eventDetailJson()), businessName: 'Acme Events'),
        ),
        locale: locale,
      );

  Future<void> openPayments(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(page(locale: locale));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab.payments')));
    await tester.pumpAndSettle();
  }

  Future<void> openPay(WidgetTester tester, String chargeId) async {
    await tester.tap(find.byKey(Key('charge.pay.$chargeId')));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, Key key) => tester.widget<Text>(find.byKey(key)).data!;

  testWidgets('a Payments tab after the menu, only when the module is on', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tab.payments')), findsOneWidget);
    expect(find.text('Payments'), findsOneWidget);
    expect(repository.chargeReads, 1, reason: 'the charges are read when the module is there');

    repository.detail = EventDetailModel.fromJson(eventDetailJson(modules: modulesJson()));
    repository.chargeReads = 0;
    await tester.pumpWidget(Container());
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tab.payments')), findsNothing);
    expect(repository.chargeReads, 0, reason: 'no module, no call');
  });

  testWidgets('the banner, the totals, and each charge with amount, due date and state', (tester) async {
    await openPayments(tester);

    expect(find.byKey(const Key('payments.simulated')), findsOneWidget);
    expect(find.text('Payments here are simulated: no money is charged.'), findsOneWidget);

    expect(textOf(tester, const Key('payments.total')), contains('2,100.00'));
    expect(textOf(tester, const Key('payments.paid')), contains('100.00'));
    expect(textOf(tester, const Key('payments.outstanding')), contains('2,000.00'));
    expect(textOf(tester, const Key('payments.overdue')), contains('500.00'));

    expect(textOf(tester, const Key('charge.amount.c1')), contains('500.00'));
    expect(find.byKey(const Key('charge.state.c1.overdue')), findsOneWidget);
    expect(textOf(tester, const Key('charge.details.c1')), 'Due Jan 10, 2027');
    expect(find.byKey(const Key('charge.state.c2.pending')), findsOneWidget);
    expect(find.byKey(const Key('charge.state.c3.paid')), findsOneWidget);
    expect(textOf(tester, const Key('charge.details.c3')), contains('Marked as paid by Acme Events on Dec 1, 2026'));
    expect(textOf(tester, const Key('charge.details.c3')), contains('Reference TRF-889'));

    expect(find.byKey(const Key('charge.pay.c1')), findsOneWidget);
    expect(find.byKey(const Key('charge.pay.c2')), findsOneWidget);
    expect(find.byKey(const Key('charge.pay.c3')), findsNothing, reason: 'a paid charge is not paid again');
  });

  testWidgets('read-only payments (a released event): the charges, no Pay', (tester) async {
    repository.detail =
        EventDetailModel.fromJson(eventDetailJson(modules: modulesJson(paymentsEditable: false, payments: true)));
    await openPayments(tester);
    expect(find.byKey(const Key('charge.c1')), findsOneWidget);
    expect(find.byKey(const Key('charge.pay.c1')), findsNothing);
    expect(find.byKey(const Key('charge.pay.c2')), findsNothing);
  });

  testWidgets('the pay dialog: what, how much, that it is simulated, two outcomes, no field', (tester) async {
    await openPayments(tester);
    await openPay(tester, 'c2');

    final dialog = find.byKey(const Key('pay.dialog'));
    expect(dialog, findsOneWidget);
    expect(textOf(tester, const Key('pay.description')), 'Balance');
    expect(textOf(tester, const Key('pay.amount')), contains('1,500.00'));
    expect(find.text('Simulated payment: no money moves.'), findsOneWidget);
    expect(find.text('Simulate a successful payment'), findsOneWidget);
    expect(find.text('Simulate a declined payment'), findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.byType(EditableText)), findsNothing,
        reason: 'never any card field');

    await tester.tap(find.byKey(const Key('pay.close')));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(repository.payments, isEmpty);
  });

  testWidgets('a decline says so and keeps the charge pending; then a success shows the reference', (tester) async {
    await openPayments(tester);
    await openPay(tester, 'c2');

    await tester.tap(find.byKey(const Key('pay.decline')));
    await tester.pumpAndSettle();
    expect(repository.payments, [('c2', false)]);
    expect(find.byKey(const Key('pay.result.declined')), findsOneWidget);
    expect(find.textContaining('was declined. Nothing was charged'), findsOneWidget);
    expect(find.byKey(const Key('pay.succeed')), findsOneWidget, reason: 'a decline can be tried again');

    await tester.tap(find.byKey(const Key('pay.succeed')));
    await tester.pumpAndSettle();
    expect(repository.payments, [('c2', false), ('c2', true)]);
    expect(find.byKey(const Key('pay.result.succeeded')), findsOneWidget);
    expect(find.textContaining('Reference SIM-AB12CD34EF56'), findsWidgets);
    expect(find.byKey(const Key('pay.succeed')), findsNothing, reason: 'paid: nothing left to simulate');
    expect(find.byKey(const Key('pay.decline')), findsNothing);

    await tester.tap(find.byKey(const Key('pay.close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('charge.state.c2.paid')), findsOneWidget);
    expect(find.byKey(const Key('charge.pay.c2')), findsNothing);
    expect(textOf(tester, const Key('charge.details.c2')), contains('(simulated)'));
    expect(textOf(tester, const Key('charge.details.c2')), contains('Reference SIM-AB12CD34EF56'));
    expect(textOf(tester, const Key('payments.paid')), contains('1,600.00'));
    expect(textOf(tester, const Key('payments.outstanding')), contains('500.00'));
  });

  testWidgets('charge_closed and payments_unavailable are told in the app\'s words, in the dialog', (tester) async {
    await openPayments(tester);

    repository.paymentRefusals.add(const ApiFailure('raw', status: 409, code: 'payments_unavailable'));
    await openPay(tester, 'c2');
    await tester.tap(find.byKey(const Key('pay.succeed')));
    await tester.pumpAndSettle();
    expect(find.text('Payments are not available right now.'), findsOneWidget);
    expect(find.text('raw'), findsNothing);
    expect(find.byKey(const Key('pay.succeed')), findsNothing);
    await tester.tap(find.byKey(const Key('pay.close')));
    await tester.pumpAndSettle();

    repository.paymentRefusals.add(const ApiFailure('raw', status: 409, code: 'charge_closed'));
    final reads = repository.chargeReads;
    await openPay(tester, 'c1');
    await tester.tap(find.byKey(const Key('pay.succeed')));
    await tester.pumpAndSettle();
    expect(find.text('This charge is no longer open: it was paid or cancelled in the meantime.'), findsOneWidget);
    expect(repository.chargeReads, reads + 1, reason: 'the charges are read again');
  });

  for (final refusal in const [
    ApiFailure('raw', status: 403, code: 'module_off'),
    ApiFailure('raw', status: 409, code: 'released'),
  ]) {
    testWidgets('${refusal.code}: the dialog closes, the app says why, and the event is read again', (tester) async {
      await openPayments(tester);
      final reads = repository.eventReads;
      repository.paymentRefusals.add(refusal);
      // Payments switched off meanwhile: the next read of the event has no tab.
      repository.detail = EventDetailModel.fromJson(eventDetailJson(modules: modulesJson()));
      await openPay(tester, 'c2');
      await tester.tap(find.byKey(const Key('pay.succeed')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pay.dialog')), findsNothing);
      expect(find.text('raw'), findsNothing);
      expect(
        find.text(refusal.code == 'module_off'
            ? 'This is no longer available for this event.'
            : 'This event was released: it can be read, not changed.'),
        findsOneWidget,
      );
      expect(repository.eventReads, reads + 1);
      expect(find.byKey(const Key('tab.payments')), findsNothing);
    });
  }

  testWidgets('in Portuguese', (tester) async {
    await openPayments(tester, locale: const Locale('pt'));
    expect(find.text('Pagamentos'), findsOneWidget);
    expect(find.text('Os pagamentos aqui são simulados: não é cobrado dinheiro.'), findsOneWidget);
    await openPay(tester, 'c2');
    expect(find.text('Simular um pagamento bem-sucedido'), findsOneWidget);
    expect(find.text('Simular um pagamento recusado'), findsOneWidget);
  });

  testWidgets('a language switch reads the event, the menu and the charges again', (tester) async {
    await openPayments(tester);
    final events = repository.eventReads;
    final menus = repository.menuReads;
    final charges = repository.chargeReads;

    await tester.pumpWidget(page(locale: const Locale('fr')));
    await tester.pumpAndSettle();

    expect(repository.eventReads, events + 1);
    expect(repository.menuReads, greaterThan(menus));
    expect(repository.chargeReads, greaterThan(charges));
    expect(find.text('Paiements'), findsOneWidget);
  });
}
