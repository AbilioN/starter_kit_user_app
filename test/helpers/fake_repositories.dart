import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/features/account/domain/entities/account.dart';
import 'package:starter_kit/features/account/domain/repositories/account_repository.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/element_type.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/portal/data/models/menu_models.dart';
import 'package:starter_kit/features/portal/data/models/payment_models.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/data/models/proposal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/menu_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/payment_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/proposal_entities.dart';
import 'package:starter_kit/features/portal/domain/repositories/portal_repository.dart';
import 'package:starter_kit/features/portal/domain/services/menu_rules.dart';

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

  final List<String?> localeUpdates = [];

  @override
  Future<Either<Failure, Account>> updateAccount({String? name, String? locale}) async {
    localeUpdates.add(locale);
    return Right(locale == null ? testAccount : testAccount.copyWith(locale: locale));
  }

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

  /// The event's menu, kept as the CRM would (docs/30 §4): versions,
  /// completeness on submit.
  EventMenu menu = EventMenuModel.fromJson(menuViewJson());
  int menuReads = 0;
  final List<(int, MenuSelection)> menuSaves = [];
  final List<int> menuSubmits = [];
  final List<(String, Map<String, String?>)> dishes = [];

  /// Answered instead, once each, by the next menu calls.
  final List<Failure> menuRefusals = [];

  /// When set, menu and charge reads wait for it: a reload in flight.
  Completer<void>? readGate;

  /// The event's charges, kept as the CRM would (docs/31 §4.4): a simulated
  /// success marks one paid and moves the totals; a decline changes nothing.
  EventCharges charges = PaymentModels.chargesFromJson(chargesJson());
  int chargeReads = 0;
  final List<(String, bool)> payments = [];

  /// Answered instead, once each, by the next payment calls.
  final List<Failure> paymentRefusals = [];
  List<PortalEvent> eventList = [EventDetailModel.fromJson(eventDetailJson())];
  final List<List<GuestDraft>> added = [];
  final List<(String, String?)> seated = [];
  final List<String> deleted = [];
  int _next = 100;

  /// `prospect` or `client` (docs/32 §5.1); null as a server older than it.
  String? relationship;

  /// What `/home` lists; null: the events section.
  List<HomeSection>? sections;
  int eventListReads = 0;

  @override
  Future<Either<Failure, PortalMe>> me(String tenant) async => Right(PortalMe(
        name: 'Ana Lima',
        email: 'ana@example.test',
        business: const PortalBusiness(name: 'Acme Events', primaryColor: '#0EA5E9'),
        relationship: relationship,
      ));

  @override
  Future<Either<Failure, List<HomeSection>>> home(String tenant) async =>
      Right(sections ?? [HomeSection(type: HomeSection.events, title: 'Your events', count: eventList.length)]);

  @override
  Future<Either<Failure, List<PortalEvent>>> events(String tenant) async {
    eventListReads++;
    // The CRM refuses a prospect everything but proposals (docs/32 §5.1).
    if (relationship == Relationships.prospect) {
      return const Left(ApiFailure('Not a client.', status: 403, code: 'not_a_client'));
    }
    return Right(eventList);
  }

  int eventReads = 0;

  @override
  Future<Either<Failure, EventDetail>> event(String tenant, String eventId) async {
    eventReads++;
    return Right(detail);
  }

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
        modules: detail.modules,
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
  Future<Either<Failure, EventMenu>> eventMenu(String tenant, String eventId) async {
    menuReads++;
    await readGate?.future;
    return Right(menu);
  }

  Failure? _refusal() => menuRefusals.isEmpty ? null : menuRefusals.removeAt(0);

  static const _conflict =
      ApiFailure('Someone saved first.', status: 409, code: 'version_conflict', data: {'version': 9});

  @override
  Future<Either<Failure, EventMenu>> saveEventMenu(
    String tenant,
    String eventId, {
    required int baseVersion,
    required MenuSelection selection,
  }) async {
    menuSaves.add((baseVersion, selection));
    if (_refusal() case final Failure failure) return Left(failure);
    if (baseVersion != menu.version) return const Left(_conflict);
    menu = menu.copyWith(selection: selection, version: menu.version + 1, state: MenuStates.draft);
    return Right(menu);
  }

  @override
  Future<Either<Failure, EventMenu>> submitEventMenu(String tenant, String eventId, {required int baseVersion}) async {
    menuSubmits.add(baseVersion);
    if (_refusal() case final Failure failure) return Left(failure);
    if (baseVersion != menu.version) return const Left(_conflict);
    final check = MenuRules.check(menu, menu.selection);
    if (!check.isComplete) {
      return Left(ApiFailure('The menu is not complete.', status: 422, code: 'menu_incomplete', fieldErrors: {
        for (final id in check.groups.keys) 'options.$id': 'Not enough options.',
      }));
    }
    menu = menu.copyWith(state: MenuStates.submitted, version: menu.version + 1);
    return Right(menu);
  }

  @override
  Future<Either<Failure, EventMenu>> setGuestDishes(
    String tenant,
    String eventId,
    String guestId,
    Map<String, String?> dishes,
  ) async {
    this.dishes.add((guestId, dishes));
    if (_refusal() case final Failure failure) return Left(failure);
    menu = menu.copyWith(guests: [
      for (final g in menu.guests)
        g.guestId != guestId
            ? g
            : MenuGuest(guestId: g.guestId, name: g.name, child: g.child, menuId: g.menuId, dishes: {
                ...g.dishes,
                for (final entry in dishes.entries)
                  entry.key: entry.value == null
                      ? GuestDish(optionId: menu.selection.picked(entry.key).first)
                      : GuestDish(optionId: entry.value!, suggested: false),
              }),
    ]);
    return Right(menu);
  }

  @override
  Future<Either<Failure, EventCharges>> eventCharges(String tenant, String eventId) async {
    chargeReads++;
    await readGate?.future;
    return Right(charges);
  }

  @override
  Future<Either<Failure, PaymentResult>> simulatePayment(
    String tenant,
    String eventId,
    String chargeId, {
    required bool succeed,
  }) async {
    payments.add((chargeId, succeed));
    if (paymentRefusals.isNotEmpty) return Left(paymentRefusals.removeAt(0));
    final charge = charges.charges.firstWhere((c) => c.id == chargeId);
    if (!charge.isPending) {
      return const Left(ApiFailure('Charge closed.', status: 409, code: 'charge_closed'));
    }
    if (!succeed) {
      return Right(PaymentResult(outcome: 'declined', reason: 'simulated', charge: charge, totals: charges.totals));
    }
    final paid = Charge(
      id: charge.id,
      description: charge.description,
      amount: charge.amount,
      currency: charge.currency,
      dueOn: charge.dueOn,
      state: ChargeStates.paid,
      paidAt: '2026-12-12T10:00:00Z',
      paidVia: ChargeVia.portal,
      reference: 'SIM-AB12CD34EF56',
    );
    String sum(Iterable<Charge> list) =>
        list.fold<double>(0, (total, c) => total + double.parse(c.amount)).toStringAsFixed(2);
    final next = [for (final c in charges.charges) c.id == chargeId ? paid : c];
    final totals = ChargeTotals(
      total: sum(next),
      paid: sum(next.where((c) => c.isPaid)),
      outstanding: sum(next.where((c) => c.isPending)),
      overdue: sum(next.where((c) => c.isPending && c.overdue)),
    );
    charges = charges.withCharge(paid, totals);
    return Right(PaymentResult(outcome: 'succeeded', charge: paid, totals: totals));
  }

  /// The business's proposals, kept as the CRM would (docs/32 §5.2).
  List<ProposalSummary> proposalList = ProposalModels.listFromJson([proposalRow()]);
  ProposalDetail proposalDetail = ProposalModels.detailFromJson(proposalJson());
  int proposalReads = 0;
  final List<(String, String?)> accepts = [];
  final List<String?> declines = [];
  final List<bool> pdfReads = [];

  /// What reading the proposal answers instead (a withdrawn one is a 404).
  Failure? proposalReadFailure;

  /// Answered instead, once each, by the next proposal writes.
  final List<Failure> proposalRefusals = [];

  @override
  Future<Either<Failure, List<ProposalSummary>>> proposals(String tenant) async => Right(proposalList);

  @override
  Future<Either<Failure, ProposalDetail>> proposal(String tenant, String proposalId) async {
    proposalReads++;
    await readGate?.future;
    if (proposalReadFailure case final Failure failure) return Left(failure);
    return Right(proposalDetail);
  }

  @override
  Future<Either<Failure, ProposalAccepted>> acceptProposal(
    String tenant,
    String proposalId, {
    required String signerName,
    required String? documentSha256,
  }) async {
    accepts.add((signerName, documentSha256));
    if (proposalRefusals.isNotEmpty) return Left(proposalRefusals.removeAt(0));
    proposalDetail = ProposalModels.detailFromJson({
      ...proposalJson(state: 'accepted'),
      'acceptance': {'signer_name': signerName, 'via': 'portal', 'accepted_at': '2026-12-13T09:30:00Z'},
    });
    relationship = Relationships.client;
    return Right(ProposalAccepted(proposal: proposalDetail, relationship: relationship));
  }

  @override
  Future<Either<Failure, ProposalDetail>> declineProposal(String tenant, String proposalId, {String? reason}) async {
    declines.add(reason);
    if (proposalRefusals.isNotEmpty) return Left(proposalRefusals.removeAt(0));
    proposalDetail = ProposalModels.detailFromJson({...proposalJson(state: 'declined'), 'decline_reason': reason});
    return Right(proposalDetail);
  }

  @override
  Future<Either<Failure, List<int>>> proposalPdf(String tenant, String proposalId, {bool signed = false}) async {
    pdfReads.add(signed);
    return const Right([37, 80, 68, 70]); // %PDF
  }

  @override
  void forgetTokens() {}
}
