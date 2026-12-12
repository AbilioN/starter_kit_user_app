import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/event_bloc.dart';
import 'package:starter_kit/features/portal/presentation/widgets/guests_tab.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_fixtures.dart';

EventBloc eventBloc(FakePortalRepository repository) => EventBloc(
      ref: const EventRef('acme', 'ev1'),
      getEvent: GetEventUseCase(repository),
      addGuests: AddGuestsUseCase(repository),
      updateGuest: UpdateGuestUseCase(repository),
      deleteGuest: DeleteGuestUseCase(repository),
      setSeat: SetSeatUseCase(repository),
      savePlan: SavePlanUseCase(repository),
    );

void main() {
  late FakePortalRepository repository;

  setUp(() => repository = FakePortalRepository());

  Widget page() => testApp(BlocProvider(
        create: (_) => eventBloc(repository)..add(const EventLoadRequested()),
        child: const Scaffold(body: GuestsTab()),
      ));

  testWidgets('lists the guests with their group, seat and needs', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Rui'), findsOneWidget);
    expect(find.text('Bia'), findsOneWidget);
    expect(find.textContaining('1 · 1'), findsOneWidget, reason: "Ana's seat, by its label");
    expect(find.text('Peanuts'), findsOneWidget);
    expect(find.byIcon(Icons.accessible), findsOneWidget);
  });

  testWidgets('search matches names and groups', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('guests.search')), 'friends');
    await tester.pumpAndSettle();
    expect(find.text('Bia'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);

    await tester.enterText(find.byKey(const Key('guests.search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No guest matches.'), findsOneWidget);
  });

  testWidgets('adds one guest with a group and tags', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('guests.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('guest.name')), '  Leo  ');
    await tester.enterText(find.byKey(const Key('guest.group')), 'Kids');
    await tester.tap(find.text('Child'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('guest.save')));
    await tester.pumpAndSettle();

    final draft = repository.added.single.single;
    expect(draft.name, 'Leo');
    expect(draft.groupLabel, 'Kids');
    expect(draft.tags, [GuestTags.child]);
    expect(find.text('Leo'), findsOneWidget);
  });

  testWidgets('a guest needs a name', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('guests.add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('guest.save')));
    await tester.pumpAndSettle();

    expect(repository.added, isEmpty);
    expect(find.byKey(const Key('guest.name')), findsOneWidget, reason: 'the dialog stays open');
  });

  testWidgets('pastes a list, one name per line, blank lines ignored', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('guests.paste')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('paste.names')), 'Joe\n\n  Mia \nLeo\n');
    await tester.pumpAndSettle();
    expect(find.text('3 names'), findsOneWidget);
    await tester.tap(find.byKey(const Key('paste.add')));
    await tester.pumpAndSettle();

    expect(repository.added.single.map((g) => g.name), ['Joe', 'Mia', 'Leo']);
    expect(find.text('Mia'), findsOneWidget);
  });

  testWidgets('deletes a guest after confirming', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('guest.menu.g2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('guest.confirmDelete')));
    await tester.pumpAndSettle();

    expect(repository.deleted, ['g2']);
    expect(find.text('Rui'), findsNothing);
  });

  testWidgets('read-only when the event no longer accepts changes', (tester) async {
    repository.detail = EventDetailModel.fromJson({
      ...eventDetailJson(),
      'state': 'released',
      'can': {'guests': false, 'seat': false, 'rearrange': false},
    });
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.byKey(const Key('guests.add')), findsNothing);
    expect(find.byKey(const Key('guests.paste')), findsNothing);
    expect(find.byKey(const Key('guest.menu.g1')), findsNothing);
  });
}
