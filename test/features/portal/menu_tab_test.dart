import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/portal/data/models/menu_models.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/event_bloc.dart';
import 'package:starter_kit/features/portal/presentation/bloc/plan_edit_cubit.dart';
import 'package:starter_kit/features/portal/presentation/pages/event_page.dart';
import 'package:starter_kit/features/portal/presentation/widgets/menu_labels.dart';
import 'package:starter_kit/features/portal/presentation/widgets/menu_tab.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_blocs.dart';
import '../../helpers/portal_fixtures.dart';

void main() {
  late FakePortalRepository repository;

  setUp(() {
    repository = FakePortalRepository()..detail = EventDetailModel.fromJson(eventDetailJson(modules: modulesJson()));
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

  /// A tall screen, so the whole Menu tab is built without scrolling.
  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> openMenu(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    tall(tester);
    await tester.pumpWidget(page(locale: locale));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab.menu')));
    await tester.pumpAndSettle();
  }

  testWidgets('the tabs follow the modules, in order, skipping unknown types', (tester) async {
    repository.detail = EventDetailModel.fromJson(eventDetailJson(modules: [
      {'type': 'menu', 'editable': true, 'state': 'draft'},
      {'type': 'raffle', 'editable': true},
      {'type': 'guests', 'editable': true},
    ]));
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tab.menu')), findsOneWidget);
    expect(find.byKey(const Key('tab.guests')), findsOneWidget);
    expect(find.byKey(const Key('tab.plan')), findsNothing, reason: 'not sent: off');
    expect(find.byKey(const Key('tab.seating')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('tab.menu'))).left,
        lessThan(tester.getRect(find.byKey(const Key('tab.guests'))).left));
    expect(find.byType(MenuTab), findsOneWidget, reason: 'the first tab is the menu');
    expect(repository.menuReads, 1);
  });

  testWidgets('four tabs when the menu is on; the menu is read once', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    for (final type in ['plan', 'guests', 'seating', 'menu']) {
      expect(find.byKey(Key('tab.$type')), findsOneWidget);
    }
    expect(find.text('Menu'), findsOneWidget);
    expect(repository.menuReads, 1);
  });

  testWidgets('the menu: state, deadline, cards, courses, dishes and totals', (tester) async {
    await openMenu(tester);

    expect(find.byKey(const Key('menu.state.draft')), findsOneWidget);
    expect(find.textContaining('You can change it until May 14, 2027'), findsOneWidget);
    expect(find.textContaining('send it to Acme Events when it is ready'), findsOneWidget);

    Finder inCard(String menuId, String text) =>
        find.descendant(of: find.byKey(Key('menu.card.$menuId')), matching: find.text(text));
    expect(inCard('m1', 'Classic'), findsOneWidget);
    expect(inCard('m2', 'Garden'), findsOneWidget);
    expect(find.text('€85.00 per person'), findsOneWidget);
    expect(find.text('Chosen'), findsOneWidget);

    expect(find.text('Starters'), findsOneWidget);
    expect(find.byKey(const Key('menu.rule.g_st')), findsOneWidget);
    expect(find.text('Choose 1 to 2'), findsNWidgets(2));
    expect(find.text('Everything you pick is served to everyone.'), findsOneWidget);
    expect(find.textContaining('Each guest gets one of the dishes you pick'), findsOneWidget);
    expect(find.text('Contains: Celery'), findsOneWidget);
    expect(find.text('Contains: Mustard, Eggs'), findsOneWidget);
    expect(find.text('Gluten-free'), findsOneWidget);
    expect(find.text('+€5.00 per person'), findsOneWidget);

    expect(find.text("Children's menu"), findsOneWidget, reason: 'Bia is tagged as a child on the list');

    expect(find.text('2 adults · 0 children'), findsOneWidget);
    expect(find.text('× 2'), findsOneWidget);
    expect(find.text('Estimated total'), findsOneWidget);
    expect(find.text('€170.00'), findsOneWidget);
    expect(find.text('An estimate only: not a quote or an invoice.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("no children's menu choice without children", (tester) async {
    final json = eventDetailJson(modules: modulesJson());
    for (final guest in (json['guests'] as List).cast<Map<String, dynamic>>()) {
      guest['tags'] = <String>[];
    }
    repository.detail = EventDetailModel.fromJson(json);
    await openMenu(tester);

    expect(find.text("Children's menu"), findsNothing);
    expect(find.byKey(const Key('menu.card.mk')), findsNothing);
  });

  testWidgets('choose, save as a draft, then send', (tester) async {
    await openMenu(tester);

    await tester.tap(find.byKey(const Key('menu.option.o_salad')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.unsaved')), findsOneWidget);
    expect(find.text('The totals update when you save.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu.save')));
    await tester.pumpAndSettle();
    expect(repository.menuSaves.single.$2.picked('g_st'), ['o_soup', 'o_salad']);
    expect(find.text('Menu saved as a draft.'), findsOneWidget);
    expect(find.byKey(const Key('menu.unsaved')), findsNothing);

    await tester.tap(find.byKey(const Key('menu.submit')));
    await tester.pumpAndSettle();
    expect(repository.menuSubmits, [4]);
    expect(find.text('Menu sent to Acme Events.'), findsOneWidget);
    expect(find.byKey(const Key('menu.state.submitted')), findsOneWidget);
    expect(find.textContaining('waiting for approval'), findsOneWidget);
    final send = tester.widget<FilledButton>(find.byKey(const Key('menu.submit')));
    expect(send.onPressed, isNull, reason: 'nothing new to send');
  });

  testWidgets('a full course refuses another dish; a missing one is marked on send', (tester) async {
    await openMenu(tester);

    // Two mains picked of at most two: the third is disabled.
    await tester.tap(find.byKey(const Key('menu.option.o_risotto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.unsaved')), findsNothing);

    await tester.tap(find.byKey(const Key('menu.option.o_veal')));
    await tester.tap(find.byKey(const Key('menu.option.o_fish')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('menu.problem.g_main')), findsOneWidget);
    expect(find.text('Choose at least 1.'), findsOneWidget);
    expect(find.text('The menu is not complete yet: see what is marked in red.'), findsOneWidget);
    expect(repository.menuSubmits, isEmpty);
  });

  testWidgets('another menu: its card is chosen and its courses replace the old ones', (tester) async {
    await openMenu(tester);

    await tester.tap(find.byKey(const Key('menu.card.m2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.courses.m2')), findsOneWidget);
    expect(find.byKey(const Key('menu.courses.m1')), findsNothing);
    expect(find.text('Curry'), findsOneWidget);
  });

  testWidgets('approved: read-only, and it says why', (tester) async {
    repository.menu = EventMenuModel.fromJson(menuViewJson(state: 'approved', editable: false, locked: true));
    await openMenu(tester);

    expect(find.byKey(const Key('menu.state.approved')), findsOneWidget);
    expect(find.text('This menu was approved by Acme Events. To change it, contact them.'), findsOneWidget);
    expect(find.byKey(const Key('menu.save')), findsNothing);
    expect(find.byKey(const Key('menu.submit')), findsNothing);

    await tester.tap(find.byKey(const Key('menu.option.o_salad')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.unsaved')), findsNothing);
  });

  testWidgets('past the deadline: read-only, and it says why', (tester) async {
    repository.menu = EventMenuModel.fromJson(menuViewJson(editable: false, locked: true));
    await openMenu(tester);

    expect(find.textContaining('Closed on May 14, 2027'), findsOneWidget);
    expect(find.text('The deadline has passed. To change the menu, contact Acme Events.'), findsOneWidget);
    expect(find.byKey(const Key('menu.submit')), findsNothing);
  });

  testWidgets("children's menu: offered when the list has children", (tester) async {
    repository.menu = EventMenuModel.fromJson(menuViewJson(withChild: true));
    await openMenu(tester);

    expect(find.text("Children's menu"), findsOneWidget);
    expect(find.text("No children's menu"), findsOneWidget);
    await tester.tap(find.byKey(const Key('menu.card.mk')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu.option.o_pasta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu.save')));
    await tester.pumpAndSettle();

    final sent = repository.menuSaves.single.$2;
    expect(sent.childMenuId, 'mk');
    expect(sent.picked('g_kid'), ['o_pasta']);
    expect(sent.picked('g_main'), ['o_veal', 'o_fish']);
  });

  testWidgets('someone saved meanwhile: reloaded, and it says so', (tester) async {
    await openMenu(tester);
    repository.menu = repository.menu.copyWith(version: 9);

    await tester.tap(find.byKey(const Key('menu.option.o_salad')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu.save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('menu.conflict')), findsOneWidget);
    expect(find.text('The menu changed'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.unsaved')), findsNothing);
  });

  testWidgets('guests: each one\'s dish, marked when suggested, and changed', (tester) async {
    tall(tester);
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab.guests')));
    await tester.pumpAndSettle();

    expect(find.text('Main course: Veal'), findsOneWidget);
    expect(find.byKey(const Key('guest.dish.suggested.g1.g_main')), findsOneWidget);
    expect(find.text('Main course: Sea bass'), findsOneWidget);
    expect(find.byKey(const Key('guest.dish.suggested.g2.g_main')), findsNothing, reason: 'Rui\'s was chosen');
    expect(find.byKey(const Key('guest.dish.g3.g_main')), findsNothing, reason: 'Bia said no: she is not counted');

    await tester.tap(find.byKey(const Key('guest.dish.g1.g_main')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dish.dialog')), findsOneWidget);
    expect(find.byKey(const Key('dish.option.o_risotto')), findsNothing, reason: 'only the picked dishes');
    await tester.tap(find.byKey(const Key('dish.option.o_fish')));
    await tester.pumpAndSettle();

    expect(repository.dishes.single.$1, 'g1');
    expect(repository.dishes.single.$2, {'g_main': 'o_fish'});
    expect(find.text('Dish saved.'), findsOneWidget);
    expect(find.byKey(const Key('guest.dish.suggested.g1.g_main')), findsNothing);
    expect(find.text('Main course: Sea bass'), findsNWidgets(2));
  });

  testWidgets('guests: no dishes when only one main is picked', (tester) async {
    repository.menu = EventMenuModel.fromJson(menuViewJson()
      ..['selection'] = {
        'menu_id': 'm1',
        'child_menu_id': null,
        'options': {
          'g_st': ['o_soup'],
          'g_main': ['o_veal'],
        },
      });
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab.guests')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('guest.dish.g1.g_main')), findsNothing);
  });

  testWidgets('a retired dish still picked: marked, and it can only be taken out', (tester) async {
    final json = menuViewJson();
    final groups = ((json['menus'] as List).first as Map<String, dynamic>)['groups'] as List;
    (((groups[1] as Map<String, dynamic>)['options'] as List).first as Map<String, dynamic>)['is_active'] = false;
    (((groups[0] as Map<String, dynamic>)['options'] as List)[2] as Map<String, dynamic>)['is_active'] = false;
    repository.menu = EventMenuModel.fromJson(json);
    await openMenu(tester);

    expect(find.text('No longer offered'), findsOneWidget, reason: 'veal, still picked');
    expect(find.byKey(const Key('menu.option.o_ham')), findsNothing, reason: 'retired and not picked');

    await tester.tap(find.byKey(const Key('menu.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Something chosen here is no longer offered. Check this course.'), findsOneWidget);
    expect(repository.menuSubmits, isEmpty);

    await tester.tap(find.byKey(const Key('menu.option.o_veal')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.option.o_veal')), findsNothing);
    expect(find.byKey(const Key('menu.problem.g_main')), findsNothing);
  });

  testWidgets('allergens and tags in the reader\'s language', (tester) async {
    await openMenu(tester, locale: const Locale('pt'));

    expect(find.text('Contém: Aipo'), findsOneWidget);
    expect(find.text('Contém: Mostarda, Ovos'), findsOneWidget);
    expect(find.text('Sem glúten'), findsOneWidget);
    expect(find.text('Enviar para Acme Events'), findsOneWidget);
  });

  testWidgets('a dish with photos shows the first; tapping it opens a gallery with the dish\'s name', (tester) async {
    await openMenu(tester);

    final thumb = find.byKey(const Key('dish.photo.o_veal'));
    expect(thumb, findsOneWidget);
    expect(find.byKey(const Key('dish.photo.o_soup')), findsNothing, reason: 'no photo, no thumbnail');
    final image = tester.widget<Image>(find.descendant(of: thumb, matching: find.byType(Image)));
    expect((image.image as NetworkImage).url, endsWith('/storage/dishes/veal-1.jpg'));

    final picks = repository.menuSaves.length;
    await tester.tap(thumb);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dish.gallery')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('dish.gallery.name'))).data, 'Veal');
    expect(tester.widget<Text>(find.byKey(const Key('dish.gallery.position'))).data, '1 of 2');
    expect(find.byKey(const Key('dish.gallery.previous')), findsNothing);

    await tester.drag(find.byKey(const Key('dish.gallery.pages')), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('dish.gallery.position'))).data, '2 of 2');
    expect(find.byKey(const Key('dish.gallery.photo.ph2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('dish.gallery.previous')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('dish.gallery.position'))).data, '1 of 2');

    await tester.tap(find.byKey(const Key('dish.gallery.close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dish.gallery')), findsNothing);
    expect(repository.menuSaves.length, picks);
    expect(find.byKey(const Key('menu.unsaved')), findsNothing, reason: 'looking at photos picks nothing');
  });

  testWidgets('the photos can be seen once the menu is read-only', (tester) async {
    repository.menu = EventMenuModel.fromJson(menuViewJson(state: 'submitted', editable: false));
    await openMenu(tester);
    await tester.tap(find.byKey(const Key('dish.photo.o_veal')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dish.gallery')), findsOneWidget);
  });

  testWidgets('a deadline shows its year only when it is not this year (as the web)', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(testApp(Builder(builder: (c) {
      context = c;
      return const SizedBox.shrink();
    })));
    final now = DateTime(2027, 3, 1);
    String label(String closesAt) => closesAtLabel(context, closesAt, now: now).replaceAll('\u202f', ' ');
    expect(label('2027-05-14T16:00:00+01:00'), 'May 14 4:00 PM');
    expect(label('2027-05-14T00:00:00'), 'May 13', reason: 'midnight: the day before');
    expect(label('2028-01-02T00:00:00'), 'January 1, 2028');
    expect(label('2028-01-01T00:00:00'), 'December 31', reason: 'the end of this year\'s last day');
    expect(label('2026-11-02T09:30:00'), 'November 2, 2026 9:30 AM');
  });
}
