import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/floor_plan/presentation/widgets/plan_painter.dart';
import 'package:starter_kit/features/floor_plan/presentation/widgets/plan_view.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/plan_save_failures.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/event_bloc.dart';
import 'package:starter_kit/features/portal/presentation/bloc/plan_edit_cubit.dart';
import 'package:starter_kit/features/portal/presentation/pages/event_page.dart';
import 'package:starter_kit/features/portal/presentation/widgets/plan_tab.dart';
import 'package:starter_kit/features/portal/presentation/widgets/seating_tab.dart';
import 'package:dartz/dartz.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_fixtures.dart';
import '../../helpers/portal_blocs.dart';

/// Answers the first plan save with `unseat_required`, then accepts.
class UnseatingRepository extends FakePortalRepository {
  final List<bool> saves = [];

  @override
  Future<Either<Failure, EventDetail>> savePlan(
    String tenant,
    String eventId, {
    required int baseVersion,
    required PlanDocument document,
    int? structureVersion,
    bool unseatConfirmed = false,
  }) async {
    saves.add(unseatConfirmed);
    if (!unseatConfirmed) {
      return const Left(UnseatRequiredFailure('Some guests lose their seats.', [
        UnseatedGuest(guestId: 'g1', name: 'Ana', seatId: 't1s1'),
      ]));
    }
    return Right(detail);
  }
}

void main() {
  late FakePortalRepository repository;

  Widget page() => testApp(MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => eventBloc(repository)..add(const EventLoadRequested())),
          BlocProvider(
              create: (_) => PlanEditCubit(getElementTypes: GetElementTypesUseCase(repository), tenant: 'acme')),
          BlocProvider(create: (_) => menuCubit(repository)),
          BlocProvider(create: (_) => paymentsCubit(repository)),
        ],
        child: EventView(event: EventDetailModel.fromJson(eventDetailJson()), businessName: 'Acme Events'),
      ));

  /// Where a document point is on screen, inside the given plan view.
  Offset onScreen(WidgetTester tester, Finder view, PlanPoint point) {
    final rect = tester.getRect(view);
    final fit = PlanFit.of(rect.size, 2000, 1500);
    return rect.topLeft + fit.toLocal(point);
  }

  testWidgets('three tabs; the plan is drawn', (tester) async {
    repository = FakePortalRepository();
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('Guests'), findsOneWidget);
    expect(find.text('Seating'), findsOneWidget);
    expect(find.byType(PlanView), findsOneWidget);
    expect(find.byKey(const Key('plan.add')), findsOneWidget, reason: 'can.rearrange');
    expect(tester.takeException(), isNull);
  });

  testWidgets('seating: tap a free seat and choose a guest', (tester) async {
    repository = FakePortalRepository();
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seating'));
    await tester.pumpAndSettle();

    final view = find.descendant(of: find.byType(SeatingTab), matching: find.byType(PlanView));
    // Table 10, seat 1: centre (700, 300), chair 110 cm above.
    await tester.tapAt(onScreen(tester, view, const PlanPoint(700, 190)));
    await tester.pumpAndSettle();

    expect(find.text('Seat 10 · 1'), findsWidgets);
    await tester.tap(find.byKey(const Key('seat.guest.g2')));
    await tester.pumpAndSettle();

    expect(repository.seated, [('t10s1', 'g2')]);
    expect(find.text('Rui sits at 10 · 1.'), findsOneWidget);
  });

  testWidgets('seating: a seat sold at the box office is only "taken"', (tester) async {
    repository = FakePortalRepository();
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seating'));
    await tester.pumpAndSettle();

    final view = find.descendant(of: find.byType(SeatingTab), matching: find.byType(PlanView));
    // Row C seat 5: x = 1000 - 275 + 4 * 50.
    await tester.tapAt(onScreen(tester, view, const PlanPoint(925, 1000)));
    await tester.pumpAndSettle();

    expect(find.text('This seat is taken.'), findsOneWidget);
    expect(find.byKey(const Key('seat.guest.g2')), findsNothing);
  });

  testWidgets('seating: "Seat…" by typing a label', (tester) async {
    repository = FakePortalRepository();
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seating'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('seat.type.g3')));
    await tester.tap(find.byKey(const Key('seat.type.g3')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('seat.label')), 'c99');
    await tester.tap(find.byKey(const Key('seat.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('No seat is labelled c99.'), findsOneWidget, reason: 'an unknown label is refused');

    await tester.enterText(find.byKey(const Key('seat.label')), 'C5');
    await tester.tap(find.byKey(const Key('seat.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('C5 is taken.'), findsOneWidget, reason: 'a sold seat is refused before anything is sent');
    expect(repository.seated, isEmpty);

    await tester.enterText(find.byKey(const Key('seat.label')), 'c7');
    await tester.tap(find.byKey(const Key('seat.confirm')));
    await tester.pumpAndSettle();

    expect(repository.seated, [('c7', 'g3')]);
  });

  testWidgets('plan: select, rotate, save; unseat_required asks, then confirms', (tester) async {
    final unseating = UnseatingRepository();
    repository = unseating;
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    final view = find.descendant(of: find.byType(PlanTab), matching: find.byType(PlanView));
    await tester.tapAt(onScreen(tester, view, const PlanPoint(300, 300))); // table 1
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rotate right'));
    await tester.pumpAndSettle();

    final edit = tester.element(find.byType(PlanTab)).read<PlanEditCubit>();
    expect(edit.state.selectedId, 't1');
    expect(edit.state.document!.elementById('t1')!.rotation, 15);

    await tester.tap(find.byKey(const Key('plan.save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('unseat.dialog')), findsOneWidget);
    expect(find.text('Ana'), findsWidgets);

    await tester.tap(find.text('Save and unseat them'));
    await tester.pumpAndSettle();

    expect(unseating.saves, [false, true]);
    expect(find.text('Plan saved.'), findsOneWidget);
  });

  test('seat colours: mine, taken, free', () {
    final detail = EventDetailModel.fromJson(eventDetailJson());
    final visuals = seatVisuals(detail);
    expect(visuals['t1s1'], SeatVisual.mine);
    expect(visuals['c5'], SeatVisual.taken);
    expect(visuals['t10s1'], isNull);
  });
}
