import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/features/account/domain/entities/account.dart';
import 'package:starter_kit/features/account/domain/repositories/account_repository.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/element_type.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';
import 'package:starter_kit/features/portal/domain/repositories/portal_repository.dart';

import 'portal_fixtures.dart';

const testAccount = Account(id: 'acc_1', name: 'Ana Lima', email: 'ana@example.test', emailVerified: true, locale: 'en');

class FakeAccountRepository implements AccountRepository {
  final List<(String, String)> signIns = [];
  final StreamController<void> _expired = StreamController<void>.broadcast();

  @override
  Future<Either<Failure, Account>> signIn(String email, String password) async {
    signIns.add((email, password));
    if (password == 'right-password') return const Right(testAccount);
    return const Left(ApiFailure('These credentials do not match our records.', status: 401, code: 'invalid_credentials'));
  }

  @override
  Future<Either<Failure, Account?>> restoreSession() async => const Right(null);

  @override
  Future<Either<Failure, Account>> getAccount() async => const Right(testAccount);

  @override
  Future<Either<Failure, Account>> updateAccount({String? name, String? locale}) async => const Right(testAccount);

  @override
  Future<Either<Failure, Account>> register({
    required String name,
    required String email,
    required String password,
    required String locale,
  }) async =>
      const Right(testAccount);

  @override
  Future<Either<Failure, Account>> verifyEmail(String email, String code) async => const Right(testAccount);

  @override
  Future<Either<Failure, Unit>> resendCode(String email) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> forgotPassword(String email) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> resetPassword({required String email, required String code, required String password}) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> signOut() async => const Right(unit);

  @override
  Stream<void> get sessionExpired => _expired.stream;
}

/// One business with one event, kept in memory; every change answers the
/// event as it now is, like the CRM.
class FakePortalRepository implements PortalRepository {
  late EventDetail detail = EventDetailModel.fromJson(eventDetailJson());
  List<PortalEvent> eventList = [EventDetailModel.fromJson(eventDetailJson())];
  final List<List<GuestDraft>> added = [];
  final List<(String, String?)> seated = [];
  final List<String> deleted = [];
  int _next = 100;

  @override
  Future<Either<Failure, PortalMe>> me(String tenant) async => const Right(PortalMe(
        name: 'Ana Lima',
        email: 'ana@example.test',
        business: PortalBusiness(name: 'Acme Events', primaryColor: '#0EA5E9'),
      ));

  @override
  Future<Either<Failure, List<HomeSection>>> home(String tenant) async =>
      Right([HomeSection(type: HomeSection.events, title: 'Your events', count: eventList.length)]);

  @override
  Future<Either<Failure, List<PortalEvent>>> events(String tenant) async => Right(eventList);

  @override
  Future<Either<Failure, EventDetail>> event(String tenant, String eventId) async => Right(detail);

  EventDetail _with(List<Guest> guests) => detail = EventDetail(
        id: detail.id,
        title: detail.title,
        resourceName: detail.resourceName,
        startsAt: detail.startsAt,
        endsAt: detail.endsAt,
        state: detail.state,
        capacitySeated: detail.capacitySeated,
        guestCount: guests.length,
        seatedCount: guests.where((g) => g.seatId != null).length,
        can: detail.can,
        structure: detail.structure,
        plan: detail.plan,
        seats: detail.seats,
        guests: guests,
      );

  @override
  Future<Either<Failure, EventDetail>> addGuests(String tenant, String eventId, List<GuestDraft> guests) async {
    added.add(guests);
    return Right(_with([
      ...detail.guests,
      for (final g in guests)
        Guest(id: 'g${_next++}', name: g.name, groupLabel: g.groupLabel, tags: g.tags ?? const [], rsvp: g.rsvp ?? GuestRsvp.pending),
    ]));
  }

  @override
  Future<Either<Failure, EventDetail>> updateGuest(String tenant, String eventId, String guestId, GuestDraft guest) async =>
      Right(_with([
        for (final g in detail.guests)
          g.id == guestId
              ? Guest(id: g.id, name: guest.name, groupLabel: guest.groupLabel, tags: guest.tags ?? g.tags, rsvp: guest.rsvp ?? g.rsvp, seatId: g.seatId)
              : g,
      ]));

  @override
  Future<Either<Failure, EventDetail>> deleteGuest(String tenant, String eventId, String guestId) async {
    deleted.add(guestId);
    return Right(_with(detail.guests.where((g) => g.id != guestId).toList()));
  }

  @override
  Future<Either<Failure, EventDetail>> setSeat(String tenant, String eventId, String seatId, String? guestId) async {
    seated.add((seatId, guestId));
    return Right(_with([
      for (final g in detail.guests)
        if (g.id == guestId)
          Guest(id: g.id, name: g.name, groupLabel: g.groupLabel, tags: g.tags, rsvp: g.rsvp, seatId: seatId)
        else if (g.seatId == seatId)
          Guest(id: g.id, name: g.name, groupLabel: g.groupLabel, tags: g.tags, rsvp: g.rsvp)
        else
          g,
    ]));
  }

  @override
  Future<Either<Failure, List<ElementType>>> elementTypes(String tenant) async => const Right([]);

  @override
  Future<Either<Failure, EventDetail>> savePlan(
    String tenant,
    String eventId, {
    required int baseVersion,
    required PlanDocument document,
    int? structureVersion,
    bool unseatConfirmed = false,
  }) async =>
      Right(detail);

  @override
  void forgetTokens() {}
}
