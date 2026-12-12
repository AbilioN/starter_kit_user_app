import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/core/events/client_upgrades.dart';
import 'package:starter_kit/features/businesses/domain/entities/business_link.dart';
import 'package:starter_kit/features/businesses/domain/repositories/businesses_repository.dart';
import 'package:starter_kit/features/businesses/domain/entities/invitation.dart';
import 'package:starter_kit/features/businesses/domain/usecases/businesses_usecases.dart';
import 'package:starter_kit/features/businesses/presentation/bloc/my_businesses_cubit.dart';
import 'package:starter_kit/features/directory/domain/entities/business.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/data/models/proposal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/business_home_cubit.dart';
import 'package:starter_kit/features/portal/presentation/pages/business_portal_page.dart';
import 'package:starter_kit/features/portal/presentation/widgets/event_card.dart';
import 'package:starter_kit/features/portal/presentation/widgets/proposal_widgets.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_fixtures.dart';

const _portal = PortalAddress(apiBaseUrl: 'http://crm.test/api/portal/v1', tenant: 'acme');

BusinessLink _link(LinkLevel level) => BusinessLink(
      tenant: 'acme',
      level: level,
      business: const Business(tenant: 'acme', name: 'Acme Events'),
      portal: _portal,
    );

const _proposals = HomeSection(type: HomeSection.proposals, title: 'Proposals', count: 1);

/// The platform's list of businesses, answered in turns.
class _Businesses implements BusinessesRepository {
  final List<List<BusinessLink>> answers;
  int reads = 0;

  _Businesses(this.answers);

  @override
  Future<Either<Failure, List<BusinessLink>>> myBusinesses() async {
    final answer = answers[reads < answers.length ? reads : answers.length - 1];
    reads++;
    return Right(answer);
  }

  @override
  Future<Either<Failure, Invitation>> invitation(String token) => throw UnimplementedError();

  @override
  Future<Either<Failure, BusinessLink>> acceptInvitation(String token) => throw UnimplementedError();
}

void main() {
  late FakePortalRepository repository;

  setUp(() => repository = FakePortalRepository());

  group('the home of a prospect (root docs/32 §5.1)', () {
    test('never asks for events, and reads the proposals the home lists', () async {
      repository
        ..relationship = 'prospect'
        ..sections = const [_proposals];
      final home = (await GetPortalHomeUseCase(repository)('acme')).getOrElse(() => throw 'failed');
      expect(home.me.isProspect, isTrue);
      expect(repository.eventListReads, 0, reason: 'the CRM would answer not_a_client');
      expect(home.events, isEmpty);
      expect(home.proposals.map((p) => p.id), ['pr1']);
    });

    test('a client reads events, and proposals only when the home lists them', () async {
      repository.relationship = 'client';
      final plain = (await GetPortalHomeUseCase(repository)('acme')).getOrElse(() => throw 'failed');
      expect(plain.events, hasLength(1));
      expect(plain.proposals, isEmpty);

      repository.sections = [
        const HomeSection(type: HomeSection.events, title: 'Your events', count: 1),
        _proposals,
      ];
      final both = (await GetPortalHomeUseCase(repository)('acme')).getOrElse(() => throw 'failed');
      expect(both.events, hasLength(1));
      expect(both.proposals, hasLength(1));
    });

    Widget page(LinkLevel level) => testApp(BlocProvider(
          create: (_) => BusinessHomeCubit(getHome: GetPortalHomeUseCase(repository), tenant: 'acme')..load(),
          child: BusinessPortalView(link: _link(level)),
        ));

    testWidgets('shows only the proposals, each with its state', (tester) async {
      repository
        ..relationship = 'prospect'
        ..sections = const [_proposals]
        ..proposalList = ProposalModels.listFromJson([
          proposalRow(id: 'pr3'),
          proposalRow(id: 'pr2', state: 'accepted'),
          proposalRow(id: 'pr1', state: 'declined'),
          proposalRow(id: 'pr0', state: 'expired'),
        ]);
      await tester.pumpWidget(page(LinkLevel.interested));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home.prospectIntro')), findsOneWidget);
      expect(find.text('Proposals'), findsOneWidget);
      expect(find.byType(ProposalCard), findsNWidgets(4));
      expect(find.byType(EventCard), findsNothing);
      for (final label in ['Waiting for you', 'Accepted', 'Declined', 'Expired']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('€4,305.00'), findsNWidgets(4));
      expect(find.text('P-2026-0007 · version 1'), findsNWidgets(4));
    });

    testWidgets('with nothing listed, says there is nothing yet', (tester) async {
      repository
        ..relationship = 'prospect'
        ..sections = const [];
      await tester.pumpWidget(page(LinkLevel.interested));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home.nothingYet')), findsOneWidget);
      expect(find.byType(EventCard), findsNothing);
      expect(repository.eventListReads, 0);
    });

    testWidgets('a client with no sections still sees their events', (tester) async {
      repository
        ..relationship = 'client'
        ..sections = const []
        ..eventList = PortalEventModel.listFromJson([eventRow()]);
      await tester.pumpWidget(page(LinkLevel.client));
      await tester.pumpAndSettle();

      expect(find.byType(EventCard), findsOneWidget);
      expect(find.byKey(const Key('home.nothingYet')), findsNothing);
    });
  });

  group('becoming a client (root docs/32 §8)', () {
    test('the business home reads itself again when its person becomes a client', () async {
      final upgrades = ClientUpgrades();
      repository
        ..relationship = 'prospect'
        ..sections = const [_proposals];
      final cubit = BusinessHomeCubit(
        getHome: GetPortalHomeUseCase(repository),
        tenant: 'acme',
        upgrades: upgrades.stream,
      );
      await cubit.load();
      expect(cubit.state.home!.me.isProspect, isTrue);

      repository
        ..relationship = 'client'
        ..sections = null;
      upgrades.becameClient('globex'); // another business: nothing
      await pumpEventQueue();
      expect(cubit.state.home!.me.isProspect, isTrue);

      upgrades.becameClient('acme');
      await pumpEventQueue();
      expect(cubit.state.home!.me.isProspect, isFalse);
      expect(cubit.state.home!.events, hasLength(1));
      await cubit.close();
    });

    test('the list of businesses polls until the link says client, then stops', () async {
      final upgrades = ClientUpgrades();
      final businesses = _Businesses([
        [_link(LinkLevel.interested)], // the first load
        [_link(LinkLevel.interested)], // the webhook has not arrived
        [_link(LinkLevel.interested)],
        [_link(LinkLevel.client)],
      ]);
      final cubit = MyBusinessesCubit(
        GetMyBusinessesUseCase(businesses),
        upgrades: upgrades.stream,
        pollEvery: const Duration(milliseconds: 1),
      );
      await cubit.load();

      upgrades.becameClient('acme');
      await cubit.follow('acme'); // joins the poll already running: returns at once
      while (cubit.state.links.single.level != LinkLevel.client) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(businesses.reads, 4, reason: 'no read after the link said client');
      await cubit.close();
    });

    test('the poll gives up after a few reads', () async {
      final businesses = _Businesses([
        [_link(LinkLevel.interested)],
      ]);
      final cubit = MyBusinessesCubit(
        GetMyBusinessesUseCase(businesses),
        pollEvery: const Duration(milliseconds: 1),
        pollTimes: 3,
      );
      await cubit.follow('acme');
      expect(businesses.reads, 3);
      expect(cubit.state.links.single.level, LinkLevel.interested);
      await cubit.close();
    });
  });
}
