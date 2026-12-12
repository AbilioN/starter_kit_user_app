import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/businesses/domain/entities/business_link.dart';
import 'package:starter_kit/features/directory/domain/entities/business.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/business_home_cubit.dart';
import 'package:starter_kit/features/portal/presentation/pages/business_portal_page.dart';
import 'package:starter_kit/features/portal/presentation/widgets/event_card.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_fixtures.dart';

void main() {
  const link = BusinessLink(
    tenant: 'acme',
    level: LinkLevel.client,
    business: Business(tenant: 'acme', name: 'Acme Events', primaryColor: '#0EA5E9'),
    portal: PortalAddress(apiBaseUrl: 'http://crm.test/api/portal/v1', tenant: 'acme'),
  );

  late FakePortalRepository repository;

  setUp(() => repository = FakePortalRepository());

  Widget page() => testApp(BlocProvider(
        create: (_) => BusinessHomeCubit(getHome: GetPortalHomeUseCase(repository), tenant: 'acme')..load(),
        child: const BusinessPortalView(link: link),
      ));

  testWidgets('lists the events under the section the server names', (tester) async {
    repository.eventList = PortalEventModel.listFromJson([
      eventRow(),
      {
        ...eventRow(),
        'id': 'e2',
        'title': null,
        'resource': {'name': 'Garden'},
        'state': 'held',
        'hold_expires_at': '2027-01-10T12:00:00+00:00',
        'guest_count': 0,
        'seated_count': 0,
        'capacity_seated': null,
      },
    ]);

    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.text('Acme Events'), findsOneWidget); // branded header
    expect(find.text('Your events'), findsOneWidget);
    expect(find.byType(EventCard), findsNWidgets(2));
    expect(find.text('Ana & Rui'), findsOneWidget);
    expect(find.text('Garden'), findsOneWidget, reason: 'an untitled event is named by its space');
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.textContaining('Held until'), findsOneWidget);
    expect(find.text('1/3 seated'), findsOneWidget);
    expect(find.text('120 seats'), findsOneWidget);
  });

  testWidgets('says so when there are no events', (tester) async {
    repository.eventList = const [];
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.byType(EventCard), findsNothing);
    expect(find.text('No events yet.'), findsOneWidget);
  });
}
