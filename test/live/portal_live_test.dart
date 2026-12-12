// The whole client journey against the live stack, through the app's own
// data layer: a platform account (verified with the code from Mailpit), an
// inquiry, the business making the person a client, then the portal —
// guests, seating, and rearranging an adaptable hall with every 409.
//
// Skipped unless E2E_LIVE is set. It writes ONLY to the CRM's `e2e` tenant
// (rebuilt by `php artisan e2e:reset-tenant`) and registers one new platform
// account under a unique address, as the web portal's e2e suite does
// (starter_kit_portal_web/tests/e2e):
//
//   E2E_LIVE=1 flutter test test/live/portal_live_test.dart
//
// Needs the CRM (:8006, with Horizon delivering the platform webhooks), the
// platform (:8010) and its Mailpit (:8025).
import 'dart:io';
import 'dart:math' as math;

import 'package:dartz/dartz.dart' show Either;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/core/network/platform_client.dart';
import 'package:starter_kit/core/session/session_manager.dart';
import 'package:starter_kit/core/session/session_store.dart';
import 'package:starter_kit/features/account/data/datasources/account_remote_data_source.dart';
import 'package:starter_kit/features/account/data/repositories/account_repository_impl.dart';
import 'package:starter_kit/features/businesses/data/datasources/businesses_remote_data_source.dart';
import 'package:starter_kit/features/businesses/data/repositories/businesses_repository_impl.dart';
import 'package:starter_kit/features/businesses/domain/entities/business_link.dart';
import 'package:starter_kit/features/directory/data/datasources/directory_remote_data_source.dart';
import 'package:starter_kit/features/directory/data/repositories/directory_repository_impl.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/floor_plan/domain/services/plan_editing.dart';
import 'package:starter_kit/features/floor_plan/domain/services/seat_labels.dart';
import 'package:starter_kit/features/portal/data/datasources/portal_remote_data_source.dart';
import 'package:starter_kit/features/portal/data/portal/portal_client.dart';
import 'package:starter_kit/features/portal/data/portal/portal_token_provider.dart';
import 'package:starter_kit/features/portal/data/repositories/portal_repository_impl.dart';
import 'package:starter_kit/features/portal/domain/entities/plan_save_failures.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';

const tenant = 'e2e';
final env = Platform.environment;
final crmUrl = env['E2E_CRM_URL'] ?? 'http://localhost:8006';
final platformUrl = env['E2E_PLATFORM_URL'] ?? 'http://localhost:8010';
final mailpitUrl = env['E2E_MAILPIT_URL'] ?? 'http://localhost:8025';

final run = DateTime.now().millisecondsSinceEpoch.toRadixString(36) + math.Random().nextInt(1296).toRadixString(36);

T right<T>(Either<Failure, T> result) => result.fold((f) => throw StateError('unexpected failure: $f'), (v) => v);
Failure left<T>(Either<Failure, T> result) => result.fold((f) => f, (v) => throw StateError('expected a failure, got $v'));

Future<T> until<T>(String what, Future<T?> Function() probe, {Duration timeout = const Duration(seconds: 120)}) async {
  final deadline = DateTime.now().add(timeout);
  Object? last;
  while (DateTime.now().isBefore(deadline)) {
    try {
      final value = await probe();
      if (value != null && value != false) return value;
    } catch (e) {
      last = e;
    }
    await Future<void>.delayed(const Duration(seconds: 1));
  }
  throw StateError('timed out waiting for $what${last == null ? '' : ': $last'}');
}

/// The business's panel, as the `e2e` tenant's owner.
class Crm {
  final Dio dio;

  Crm(String token)
      : dio = Dio(BaseOptions(
          baseUrl: '$crmUrl/api/admin',
          queryParameters: {'tenant': tenant},
          headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
        ));

  static Future<Crm> owner() async {
    final response = await Dio().post<dynamic>(
      '$crmUrl/api/admin/login',
      queryParameters: {'tenant': tenant},
      data: {'email': 'owner@e2e.test', 'password': 'password123'},
      options: Options(headers: {'Accept': 'application/json'}),
    );
    return Crm(response.data['token'] as String);
  }

  Future<dynamic> call(String method, String path, [Object? data]) async =>
      (await dio.request<dynamic>(path, data: data, options: Options(method: method))).data;
}

Map<String, dynamic> seatRow(String id, String letter, num y) => {
      'id': id, 'kind': 'rect', 'layer': 'furniture', 'type': 'seat_row', 'x': 1000, 'y': y, 'w': 500, 'h': 50,
      'label': letter, 'props': {'row_label': letter},
      'seats': [
        for (var i = 0; i < 10; i++) {'id': '$id.s${i + 1}', 'x': -225 + 50 * i, 'y': 0, 'label': '$letter${i + 1}'},
      ],
    };

Map<String, dynamic> table(String id, String number, num x, num y) => {
      'id': id, 'kind': 'circle', 'layer': 'furniture', 'type': 'round_table_10', 'x': x, 'y': y, 'w': 180, 'h': 180,
      'label': number,
      'seats': [
        for (var i = 0; i < 10; i++)
          {
            'id': '$id.s${i + 1}',
            'x': (125 * math.sin(i * 2 * math.pi / 10) * 10).round() / 10,
            'y': (-125 * math.cos(i * 2 * math.pi / 10) * 10).round() / 10,
            'label': '${i + 1}',
          },
      ],
    };

/// The web suite's BANQUET: rows A and B, table 7 behind them.
final banquet = {
  'schema': 1, 'unit': 'cm', 'bounds': {'w': 2000, 'h': 1500}, 'icons': <String, String>{},
  'elements': [seatRow('rowA', 'A', 400), seatRow('rowB', 'B', 550), table('t7', '7', 1000, 1050)],
};

Future<String> codeFor(String email, DateTime since) => until('the code e-mailed to $email', () async {
      final mailpit = Dio(BaseOptions(baseUrl: mailpitUrl));
      final list = (await mailpit.get<dynamic>('/api/v1/messages', queryParameters: {'limit': 50})).data;
      for (final m in (list['messages'] as List)) {
        final to = (m['To'] as List).map((t) => (t['Address'] as String).toLowerCase());
        if (!to.contains(email.toLowerCase())) continue;
        if (DateTime.parse(m['Created'] as String).isBefore(since)) continue;
        final text = (await mailpit.get<dynamic>('/api/v1/message/${m['ID']}')).data['Text'] as String;
        final code = RegExp(r'^(\d{6})\s*$', multiLine: true).firstMatch(text)?.group(1);
        if (code != null) return code;
      }
      return null;
    });

void main() {
  final skip = env['E2E_LIVE'] == null ? 'set E2E_LIVE=1 to run against the live stack (e2e tenant)' : null;

  test('a person becomes a client and uses the portal through the app\'s data layer', () async {
    // The app's wiring, as portal_injection.dart builds it.
    final store = InMemorySessionStore();
    Dio platformDio() => Dio(BaseOptions(baseUrl: platformUrl));
    final session = SessionManager(store: store, refreshDio: platformDio());
    final platform = PlatformApiClient(dio: platformDio(), session: session);
    final tokens = PortalTokenProvider.platform(platform);
    final accounts = AccountRepositoryImpl(AccountRemoteDataSource(platform, session), session);
    final directory = DirectoryRepositoryImpl(DirectoryRemoteDataSource(platform));
    final businesses = BusinessesRepositoryImpl(BusinessesRemoteDataSource(platform));
    final portal = PortalRepositoryImpl(
      PortalRemoteDataSource(PortalClient(dio: Dio(), tokens: tokens, tenantInQuery: true)),
      tokens,
    );

    // The business lists itself in the directory.
    final crm = await Crm.owner();
    await crm.call('PUT', '/public-profile', {'listed': true, 'name': 'Flutter hall $run', 'kind': 'venues', 'city': 'Porto'});
    await until('e2e in the directory', () async => (await directory.business(tenant)).fold((_) => null, (b) => b));

    // A person creates an account and verifies it with the e-mailed code.
    final email = 'flutter-$run@example.test';
    final since = DateTime.now().toUtc().subtract(const Duration(seconds: 2));
    right(await accounts.register(name: 'Flutter $run', email: email, password: 'correct horse battery', locale: 'en'));
    final account = right(await accounts.verifyEmail(email, await codeFor(email, since)));
    expect(account.emailVerified, isTrue);
    expect(store.tokens, isNotNull);

    // The refresh token rotates, and the old one is now a theft signal.
    final first = store.tokens!.refreshToken;
    expect(await session.refresh(), isTrue);
    expect(store.tokens!.refreshToken, isNot(first));

    // An inquiry: interested.
    final link = right(await directory.sendInquiry(tenant, message: 'A dinner for our team, from the app.'));
    expect(link.level, LinkLevel.interested);

    // The business moves the deal to a stage that grants the portal.
    final contactsQuery = await crm.dio.get<dynamic>('/contacts', queryParameters: {'q': email});
    final contact = ((contactsQuery.data['data'] as List).cast<Map>()).firstWhere((c) => c['email'] == email);
    final deals = (await crm.dio.get<dynamic>('/deals', queryParameters: {'contact_id': contact['id']})).data['data'] as List;
    final dealId = deals.first['id'];
    final pipelines = (await crm.call('GET', '/pipelines'))['data']['pipelines'] as List;
    final pipeline = pipelines.cast<Map>().firstWhere((p) => p['is_default'] == true, orElse: () => pipelines.first as Map);
    final stage = (pipeline['stages'] as List).cast<Map>().where((s) => s['grants_portal'] == true && s['is_active'] == true).firstOrNull ??
        (await crm.call('POST', '/pipelines/${pipeline['id']}/stages', {'name': 'Client', 'grants_portal': true}))['data'];
    await crm.call('PATCH', '/deals/$dealId/stage', {'stage_id': stage['id']});
    final client = await until('the person to become a client', () async {
      final mine = right(await businesses.myBusinesses());
      return mine.where((l) => l.tenant == tenant && l.level == LinkLevel.client).firstOrNull;
    });
    expect(client.portal, isNotNull);

    // An adaptable hall booked for the deal; the box office sells B3.
    final space = (await crm.call('POST', '/resources', {'name': 'Flutter hall $run', 'customer_can_rearrange': true}))['data'];
    final layout = (await crm.call('POST', '/resources/${space['id']}/layouts', {'name': 'Banquet'}))['data'];
    await crm.call('PUT', '/space-layouts/${layout['id']}/document', {'base_version': 0, 'document': banquet});
    final day = DateTime.now().add(const Duration(days: 30));
    final date = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final created = (await crm.call('POST', '/events', {
      'resource_id': space['id'], 'deal_id': dealId, 'layout_id': layout['id'], 'date': date, 'state': 'confirmed', 'sells_seats': true,
    }))['data'];
    final eventId = '${created['id']}';
    await crm.call('PUT', '/events/$eventId/prices', {'prices': [{'section': '', 'price': 30}]});
    final buyer = (await crm.call('POST', '/contacts', {'name': 'Walk-in $run'}))['data'];
    await crm.call('POST', '/events/$eventId/sales', {'contact_id': buyer['id'], 'seat_ids': ['rowB.s3']});

    // Inside the business.
    final me = right(await portal.me(tenant));
    expect(me.business.name, isNotEmpty);
    final sections = right(await portal.home(tenant));
    expect(sections.map((s) => s.type), contains(HomeSection.events));
    final events = right(await portal.events(tenant));
    expect(events.map((e) => e.id), contains(eventId));

    var detail = right(await portal.event(tenant, eventId));
    expect(detail.can.rearrange, isTrue);
    expect(detail.seats['rowB.s3']?.taken, isTrue);
    expect(detail.seats['rowB.s3']?.guestName, isNull, reason: 'a sold seat never names the buyer');

    // Guests: a pasted list, then one edited and one removed.
    detail = right(await portal.addGuests(tenant, eventId, [
      GuestDraft(name: 'Ana $run'),
      GuestDraft(name: 'Bruno $run', groupLabel: 'Team'),
      GuestDraft(name: 'Carla $run', tags: const [GuestTags.vegan]),
    ]));
    expect(detail.guests, hasLength(3));
    final ana = detail.guests.firstWhere((g) => g.name == 'Ana $run');
    final carla = detail.guests.firstWhere((g) => g.name == 'Carla $run');
    detail = right(await portal.updateGuest(tenant, eventId, carla.id,
        GuestDraft(name: 'Carla $run', tags: const [GuestTags.vegan, GuestTags.child], allergyNote: 'Nuts', rsvp: GuestRsvp.yes)));
    final carlaNow = detail.guestById(carla.id)!;
    expect(carlaNow.tags, containsAll([GuestTags.vegan, GuestTags.child]));
    expect(carlaNow.allergyNote, 'Nuts');
    expect(carlaNow.rsvp, GuestRsvp.yes);

    // Seating by a typed label, and the sold seat refused.
    final index = SeatIndex.of(detail.plan!.document);
    final parsed = parseSeatInput('7·4', index);
    expect(parsed.isSingleSeat, isTrue);
    detail = right(await portal.setSeat(tenant, eventId, parsed.ids.single, ana.id));
    expect(detail.guestById(ana.id)!.seatId, 't7.s4');
    expect(detail.seats['t7.s4']?.guestId, ana.id);
    final sold = left(await portal.setSeat(tenant, eventId, 'rowB.s3', carla.id)) as ApiFailure;
    expect(sold.status, 409);
    expect(sold.code, 'seat_taken');

    detail = right(await portal.deleteGuest(tenant, eventId, carla.id));
    expect(detail.guestById(carla.id), isNull);

    // Rearranging: a piece from the business's palette.
    final palette = right(await portal.elementTypes(tenant));
    expect(palette, isNotEmpty);
    final plan = detail.plan!;
    final (withTable, _) = PlanEditing.add(plan.document, palette.first, const PlanPoint(1700, 300));
    detail = right(await portal.savePlan(tenant, eventId,
        baseVersion: plan.version, document: withTable, structureVersion: detail.structure?.version));
    expect(detail.plan!.version, plan.version + 1);

    // A stale version is a conflict.
    final stale = left(await portal.savePlan(tenant, eventId,
        baseVersion: plan.version, document: withTable, structureVersion: detail.structure?.version));
    expect(stale, isA<PlanVersionConflictFailure>());
    expect((stale as PlanVersionConflictFailure).currentVersion, plan.version + 1);

    // Removing row B would remove a sold seat.
    final current = detail.plan!;
    final soldSeat = left(await portal.savePlan(tenant, eventId,
        baseVersion: current.version, document: PlanEditing.delete(current.document, 'rowB'), structureVersion: detail.structure?.version));
    expect(soldSeat, isA<SoldSeatFailure>());
    expect((soldSeat as SoldSeatFailure).seatIds, contains('rowB.s3'));

    // Removing table 7 would unseat Ana: asked, then confirmed.
    final withoutTable = PlanEditing.delete(current.document, 't7');
    final ask = left(await portal.savePlan(tenant, eventId,
        baseVersion: current.version, document: withoutTable, structureVersion: detail.structure?.version));
    expect(ask, isA<UnseatRequiredFailure>());
    expect((ask as UnseatRequiredFailure).guests.map((g) => g.guestId), [ana.id]);
    detail = right(await portal.savePlan(tenant, eventId,
        baseVersion: current.version, document: withoutTable, structureVersion: detail.structure?.version, unseatConfirmed: true));
    expect(detail.guestById(ana.id)!.seatId, isNull);
    expect(detail.seats['rowB.s3']?.taken, isTrue);

    // With no cached portal token, the next call mints a new one.
    tokens.clear();
    expect(right(await portal.me(tenant)).name, isNotEmpty);

    // Presenting the rotated-away refresh token is treated as theft: the
    // platform revokes the whole chain, and the app's next refresh fails.
    final reuse = await Dio(BaseOptions(baseUrl: platformUrl, validateStatus: (_) => true))
        .post<dynamic>('/v1/auth/refresh', data: {'refresh_token': first});
    expect(reuse.statusCode, 401);
    expect(reuse.data['code'], 'refresh_token_reused');
    expect(await session.refresh(), isFalse);
    expect(store.tokens, isNull, reason: 'a refused refresh ends the session on the device');
  }, skip: skip, timeout: const Timeout(Duration(minutes: 6)));
}
