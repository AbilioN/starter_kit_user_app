// The whole client journey against the live stack, through the app's own
// data layer: a platform account (verified with the code from Mailpit), an
// inquiry, the business making the person a client, then the portal —
// guests, seating, rearranging an adaptable hall with every 409, and the
// menu (root docs/30): choose, save, send, a guest's dish, approval; and
// root docs/31: the menu read in a second language, a dish's photos, and
// simulated payments (a decline, then a success, the totals moving).
// A second test follows root docs/32 §9: a prospect (an inquiry) opens the
// business, reads the proposal the business sent, accepts and signs it,
// and becomes a client with the event.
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
import 'dart:convert';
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
import 'package:starter_kit/core/events/client_upgrades.dart';
import 'package:starter_kit/features/businesses/domain/entities/business_link.dart';
import 'package:starter_kit/features/businesses/domain/usecases/businesses_usecases.dart';
import 'package:starter_kit/features/businesses/presentation/bloc/my_businesses_cubit.dart';
import 'package:starter_kit/features/directory/data/datasources/directory_remote_data_source.dart';
import 'package:starter_kit/features/directory/data/repositories/directory_repository_impl.dart';
import 'package:starter_kit/features/floor_plan/domain/entities/plan_document.dart';
import 'package:starter_kit/features/floor_plan/domain/services/plan_editing.dart';
import 'package:starter_kit/features/floor_plan/domain/services/seat_labels.dart';
import 'package:starter_kit/features/portal/data/datasources/portal_remote_data_source.dart';
import 'package:starter_kit/features/portal/data/portal/portal_client.dart';
import 'package:starter_kit/features/portal/data/portal/portal_token_provider.dart';
import 'package:starter_kit/features/portal/data/repositories/portal_repository_impl.dart';
import 'package:starter_kit/features/portal/domain/entities/menu_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/payment_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/plan_save_failures.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/proposal_entities.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/domain/usecases/proposal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/proposal_cubit.dart';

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

/// The messages Mailpit holds for [email].
Future<List<Map>> mailTo(String email) async {
  final mailpit = Dio(BaseOptions(baseUrl: mailpitUrl));
  final list =
      (await mailpit.get<dynamic>('/api/v1/search', queryParameters: {'query': 'to:"$email"', 'limit': 50})).data;
  return (list['messages'] as List)
      .cast<Map>()
      .where((m) => (m['To'] as List).any((t) => (t['Address'] as String).toLowerCase() == email.toLowerCase()))
      .toList();
}

/// The ids of the messages [email] already has: taken before the action
/// whose e-mail is to be read. "Sent after the action" is told by these ids,
/// never by timestamps: this machine's clock steps backwards every half a
/// minute (WSL2 resyncing it), so a fresh message can carry a time earlier
/// than the moment the test asked for it.
Future<Set<String>> mailbox(String email) async => {for (final m in await mailTo(email)) '${m['ID']}'};

/// The six-digit code in the newest e-mail to [email] that is not in [before].
Future<String> codeFor(String email, Set<String> before) => until('the code e-mailed to $email', () async {
      final mailpit = Dio(BaseOptions(baseUrl: mailpitUrl));
      for (final m in (await mailTo(email)).where((m) => !before.contains('${m['ID']}'))) {
        final text = (await mailpit.get<dynamic>('/api/v1/message/${m['ID']}')).data['Text'] as String;
        final code = RegExp(r'^(\d{6})\s*$', multiLine: true).firstMatch(text)?.group(1);
        if (code != null) return code;
      }
      return null;
    });

/// A 1x1 PNG: the smallest real image the dish photo upload accepts.
final onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

String ymd(DateTime day) => '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

void main() {
  final skip = env['E2E_LIVE'] == null ? 'set E2E_LIVE=1 to run against the live stack (e2e tenant)' : null;

  // The test lists the e2e business under a throwaway name, in the same
  // platform a person browses locally: take it out of the directory again,
  // whatever the outcome (the backend's `php artisan e2e:unlist` does the
  // same from a shell).
  tearDownAll(() async {
    if (skip != null) return;
    try {
      final crm = await Crm.owner();
      await crm.call('PUT', '/public-profile', {'listed': false, 'name': 'E2E'});
    } catch (_) {
      // Best effort: the stack may be down; the next e2e reset unlists it too.
    }
  });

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
    // The language the app is set to: every portal call carries it in
    // Accept-Language (docs/31 §2.3), read at the moment of the call.
    var language = 'en';
    final portal = PortalRepositoryImpl(
      PortalRemoteDataSource(
        PortalClient(dio: Dio(), tokens: tokens, tenantInQuery: true, localeTag: () => language),
      ),
      tokens,
    );

    // The business lists itself in the directory.
    final crm = await Crm.owner();
    await crm.call('PUT', '/public-profile', {'listed': true, 'name': 'Flutter hall $run', 'kind': 'venues', 'city': 'Porto'});
    await until('e2e in the directory', () async => (await directory.business(tenant)).fold((_) => null, (b) => b));

    // A person creates an account and verifies it with the e-mailed code.
    final email = 'flutter-$run@example.test';
    final inbox = await mailbox(email);
    right(await accounts.register(name: 'Flutter $run', email: email, password: 'correct horse battery', locale: 'en'));
    final account = right(await accounts.verifyEmail(email, await codeFor(email, inbox)));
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

    // The menu (docs/30). Off until the business switches it on.
    expect(detail.tabs.map((t) => t.type), isNot(contains(PortalModuleTypes.menu)));
    final off = left(await portal.eventMenu(tenant, eventId)) as ApiFailure;
    expect(off.status, 403);
    expect(off.code, 'module_off');

    // The business writes a menu, switches the module on for this event and
    // offers it only that menu (other runs leave theirs in the tenant). The
    // default deadline (30 days before) is about now for an event 30 days
    // out, so it is set to the event's day.
    // Its text is per language (docs/31 §2): English and Portuguese.
    final written = (await crm.call('POST', '/menus', {
      'names': {'en': 'Classic $run', 'pt': 'Clássico $run'},
      'descriptions': {'en': 'Written by the app\'s live test.', 'pt': 'Escrito pelo teste da app.'},
      'price_per_person': 85,
      'for_children': false,
      'is_active': true,
      'groups': [
        {
          'names': {'en': 'Starters', 'pt': 'Entradas'},
          'min_choices': 1,
          'max_choices': 2,
          'per_guest': false,
          'options': [
            {
              'names': {'en': 'Soup', 'pt': 'Sopa'},
              'tags': ['vegan'],
              'allergens': ['celery'],
              'extra_price': null
            },
            {
              'names': {'en': 'Salad', 'pt': 'Salada'},
              'tags': ['vegetarian'],
              'allergens': ['mustard'],
              'extra_price': null
            },
          ],
        },
        {
          'names': {'en': 'Main course', 'pt': 'Prato principal'},
          'min_choices': 1,
          'max_choices': 2,
          'per_guest': true,
          'options': [
            {
              'names': {'en': 'Veal', 'pt': 'Vitela'},
              'descriptions': {'en': 'Slow roasted.', 'pt': 'Assada lentamente.'},
              'tags': [],
              'allergens': ['milk'],
              'extra_price': null
            },
            {
              'names': {'en': 'Risotto', 'pt': 'Risoto'},
              'tags': ['vegetarian'],
              'allergens': ['milk'],
              'extra_price': 5
            },
          ],
        },
      ],
    }))['data'];
    final menuId = '${written['id']}';
    await crm.call('PATCH', '/events/$eventId/portal-modules', {'menu': true});
    await crm.call('PATCH', '/events/$eventId/menu/settings', {
      'offered_menu_ids': [menuId],
      'closes_at': '${date}T00:00:00',
    });
    detail = right(await portal.event(tenant, eventId));
    expect(detail.tabs.map((t) => t.type), contains(PortalModuleTypes.menu));
    expect(detail.module(PortalModuleTypes.menu)!.editable, isTrue);
    expect(detail.module(PortalModuleTypes.menu)!.state, MenuStates.draft);

    var menu = right(await portal.eventMenu(tenant, eventId));
    expect(menu.state, MenuStates.draft);
    expect(menu.editable, isTrue);
    expect(menu.menus.map((m) => m.id), [menuId]);
    final classic = menu.menuById(menuId)!;
    expect(classic.pricePerPerson, '85.00');
    final starters = classic.groups.firstWhere((g) => g.name == 'Starters');
    final mains = classic.groups.firstWhere((g) => g.name == 'Main course');
    String option(MenuGroup group, String name) => group.options.firstWhere((o) => o.name == name).id;
    final soup = option(starters, 'Soup');
    final veal = option(mains, 'Veal');
    final risotto = option(mains, 'Risotto');
    expect(mains.optionById(veal)!.allergens, ['milk']);
    expect(mains.optionById(veal)!.photos, isEmpty);

    // The same menu in the app's other language: the business's own words
    // come back in Portuguese, ids and prices unchanged.
    language = 'pt';
    final inPortuguese = right(await portal.eventMenu(tenant, eventId)).menuById(menuId)!;
    language = 'en';
    expect(inPortuguese.name, 'Clássico $run');
    expect(inPortuguese.description, 'Escrito pelo teste da app.');
    expect(inPortuguese.groups.map((g) => g.name), ['Entradas', 'Prato principal']);
    expect(inPortuguese.groupById(mains.id)!.optionById(veal)!.name, 'Vitela');
    expect(inPortuguese.groupById(mains.id)!.optionById(veal)!.description, 'Assada lentamente.');
    expect(inPortuguese.pricePerPerson, '85.00');
    expect(right(await portal.eventMenu(tenant, eventId)).menuById(menuId)!.name, 'Classic $run');
    // The portal answers in the header's language, /me's locale included.
    language = 'pt';
    expect(right(await portal.me(tenant)).locale, 'pt');
    language = 'en';
    expect(right(await portal.me(tenant)).locale, 'en');

    // Two photos of the veal (docs/31 §3), in the order they were added:
    // the first is its thumbnail, both are in its gallery.
    final uploaded = <String>[];
    for (var i = 0; i < 2; i++) {
      final photo = (await crm.dio.post<dynamic>(
        '/menu-options/$veal/photos',
        data: FormData.fromMap({'photo': MultipartFile.fromBytes(onePixelPng, filename: 'veal-$i.png')}),
      ))
          .data['data'];
      uploaded.add('${photo['id']}');
    }
    final photos =
        right(await portal.eventMenu(tenant, eventId)).menuById(menuId)!.groupById(mains.id)!.optionById(veal)!.photos;
    expect(photos.map((p) => p.id), uploaded);
    for (final photo in photos) {
      final image = await Dio().get<List<int>>(photo.url, options: Options(responseType: ResponseType.bytes));
      expect(image.statusCode, 200, reason: 'the photo is served at its url');
      expect(image.data, onePixelPng);
    }

    // A draft may be incomplete; it cannot be sent so.
    menu = right(await portal.saveEventMenu(tenant, eventId,
        baseVersion: menu.version,
        selection: MenuSelection(menuId: menuId, options: {
          starters.id: [soup],
        })));
    final incomplete = left(await portal.submitEventMenu(tenant, eventId, baseVersion: menu.version)) as ApiFailure;
    expect(incomplete.status, 422);
    expect(incomplete.code, 'menu_incomplete');
    expect(incomplete.fieldErrors.keys, contains('options.${mains.id}'));

    // Two mains: each guest gets one of them. A stale version is a conflict.
    final before = menu.version;
    final complete = MenuSelection(menuId: menuId, options: {
      starters.id: [soup],
      mains.id: [veal, risotto],
    });
    menu = right(await portal.saveEventMenu(tenant, eventId, baseVersion: before, selection: complete));
    expect(menu.version, greaterThan(before));
    expect(menu.selection.sameAs(complete), isTrue);
    final staleMenu =
        left(await portal.saveEventMenu(tenant, eventId, baseVersion: before, selection: complete)) as ApiFailure;
    expect(staleMenu.status, 409);
    expect(staleMenu.code, 'version_conflict');

    // Each guest's dish is suggested from their needs.
    detail = right(await portal.addGuests(tenant, eventId, [
      GuestDraft(name: 'Dora $run', tags: const [GuestTags.vegetarian], rsvp: GuestRsvp.yes),
    ]));
    final dora = detail.guests.firstWhere((g) => g.name == 'Dora $run');
    menu = right(await portal.eventMenu(tenant, eventId));
    expect(menu.dishGroups(menuId).map((g) => g.id), [mains.id]);
    expect(menu.guestById(dora.id)!.dishes[mains.id], GuestDish(optionId: risotto, suggested: true));
    expect(menu.guestById(ana.id)!.dishes[mains.id], GuestDish(optionId: veal, suggested: true));

    // The client corrects one; a dish that is not a per-guest choice is refused.
    menu = right(await portal.setGuestDishes(tenant, eventId, ana.id, {mains.id: risotto}));
    expect(menu.guestById(ana.id)!.dishes[mains.id], GuestDish(optionId: risotto, suggested: false));
    final notPerGuest = left(await portal.setGuestDishes(tenant, eventId, ana.id, {starters.id: soup})) as ApiFailure;
    expect(notPerGuest.status, 422);

    // Totals: Ana, Bruno and Dora eat; two risottos carry the supplement.
    expect(menu.summary.adults, 3);
    expect(menu.summary.children, 0);
    expect(double.parse(menu.summary.estimatedTotal!), 3 * 85 + 2 * 5);
    expect(menu.summary.plates.firstWhere((p) => p.optionId == risotto).count, 2);

    // Sent, then approved by the business: locked for the client.
    menu = right(await portal.submitEventMenu(tenant, eventId, baseVersion: menu.version));
    expect(menu.state, MenuStates.submitted);
    final staff = (await crm.call('GET', '/events/$eventId/menu'))['data'];
    await crm.call('POST', '/events/$eventId/menu/approve', {'base_version': staff['version']});
    menu = right(await portal.eventMenu(tenant, eventId));
    expect(menu.state, MenuStates.approved);
    expect(menu.locked, isTrue);
    expect(menu.editable, isFalse);
    final locked =
        left(await portal.saveEventMenu(tenant, eventId, baseVersion: menu.version, selection: complete)) as ApiFailure;
    expect(locked.status, 409);
    expect(locked.code, 'menu_locked');
    final lockedDish = left(await portal.setGuestDishes(tenant, eventId, ana.id, {mains.id: null})) as ApiFailure;
    expect(lockedDish.code, 'menu_locked');
    detail = right(await portal.event(tenant, eventId));
    expect(detail.module(PortalModuleTypes.menu)!.editable, isFalse);

    // Simulated payments (docs/31 §4). Off until the business switches them on.
    expect(detail.tabs.map((t) => t.type), isNot(contains(PortalModuleTypes.payments)));
    final paymentsOff = left(await portal.eventCharges(tenant, eventId)) as ApiFailure;
    expect(paymentsOff.status, 403);
    expect(paymentsOff.code, 'module_off');

    await crm.call('PATCH', '/events/$eventId/portal-modules', {'payments': true});
    detail = right(await portal.event(tenant, eventId));
    expect(detail.tabs.last.type, PortalModuleTypes.payments, reason: 'after the menu');
    expect(detail.module(PortalModuleTypes.payments)!.editable, isTrue);
    var charges = right(await portal.eventCharges(tenant, eventId));
    expect(charges.simulated, isTrue);
    expect(charges.charges, isEmpty);

    // The business asks for a deposit (already due) and the balance.
    final yesterday = ymd(DateTime.now().subtract(const Duration(days: 1)));
    await crm
        .call('POST', '/events/$eventId/charges', {'description': 'Deposit $run', 'amount': 300, 'due_on': yesterday});
    await crm.call('POST', '/events/$eventId/charges', {'description': 'Balance $run', 'amount': 700, 'due_on': date});
    charges = right(await portal.eventCharges(tenant, eventId));
    expect(charges.charges.map((c) => c.description), ['Deposit $run', 'Balance $run']);
    final deposit = charges.charges.first;
    expect(deposit.amount, '300.00');
    expect(deposit.dueOn, yesterday);
    expect(deposit.isPending, isTrue);
    expect(deposit.overdue, isTrue);
    expect(charges.charges.last.overdue, isFalse);
    expect(
        charges.totals, const ChargeTotals(total: '1000.00', paid: '0.00', outstanding: '1000.00', overdue: '300.00'));

    // A declined simulation is an answer, not an error: nothing changes.
    final declined = right(await portal.simulatePayment(tenant, eventId, deposit.id, succeed: false));
    expect(declined.outcome, PaymentOutcomes.declined);
    expect(declined.charge.isPending, isTrue);
    expect(declined.charge.reference, isNull);
    expect(declined.reason, 'Simulated decline', reason: 'only on a decline, in the client\'s language');
    language = 'pt';
    final recusa = right(await portal.simulatePayment(tenant, eventId, deposit.id, succeed: false));
    language = 'en';
    expect(recusa.reason, 'Recusa simulada');
    expect(declined.totals.paid, '0.00');

    // A successful one: paid, with a simulated reference, the totals moved.
    final paid = right(await portal.simulatePayment(tenant, eventId, deposit.id, succeed: true));
    expect(paid.outcome, PaymentOutcomes.succeeded);
    expect(paid.charge.isPaid, isTrue);
    expect(paid.charge.paidVia, ChargeVia.portal);
    expect(paid.charge.reference, matches(RegExp(r'^SIM-[A-Z0-9]{12}$')));
    expect(paid.charge.paidAt, isNotNull);
    expect(paid.totals, const ChargeTotals(total: '1000.00', paid: '300.00', outstanding: '700.00', overdue: '0.00'));
    charges = right(await portal.eventCharges(tenant, eventId));
    expect(charges.charges.first.reference, paid.charge.reference);
    expect(charges.totals.outstanding, '700.00');

    // Paid is closed; with payments off, nothing can be paid.
    final closed = left(await portal.simulatePayment(tenant, eventId, deposit.id, succeed: true)) as ApiFailure;
    expect(closed.status, 409);
    expect(closed.code, 'charge_closed');
    expect(paid.reason, isNull, reason: 'no reason on a success');

    // The business marks the balance paid by hand (a transfer): the client
    // sees it paid "manual", with the business's reference.
    final balance = charges.charges.last;
    await crm.call('POST', '/charges/${balance.id}/mark-paid', {'reference': 'TRF-$run'});
    charges = right(await portal.eventCharges(tenant, eventId));
    final settled = charges.charges.firstWhere((c) => c.id == balance.id);
    expect(settled.isPaid, isTrue);
    expect(settled.paidVia, ChargeVia.manual);
    expect(settled.reference, 'TRF-$run');
    expect(charges.totals, const ChargeTotals(total: '1000.00', paid: '1000.00', outstanding: '0.00', overdue: '0.00'));
    await crm.call('PATCH', '/events/$eventId/portal-modules', {'payments': false});
    final offNow =
        left(await portal.simulatePayment(tenant, eventId, charges.charges.last.id, succeed: true)) as ApiFailure;
    expect(offNow.status, 403);
    expect(offNow.code, 'module_off', reason: 'module_off comes before charge_closed');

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

  test('a prospect reads a proposal, accepts and signs it, and becomes a client with the event (docs/32 §9)', () async {
    final store = InMemorySessionStore();
    Dio platformDio() => Dio(BaseOptions(baseUrl: platformUrl));
    final session = SessionManager(store: store, refreshDio: platformDio());
    final platform = PlatformApiClient(dio: platformDio(), session: session);
    final tokens = PortalTokenProvider.platform(platform);
    final accounts = AccountRepositoryImpl(AccountRemoteDataSource(platform, session), session);
    final directory = DirectoryRepositoryImpl(DirectoryRemoteDataSource(platform));
    final businesses = BusinessesRepositoryImpl(BusinessesRemoteDataSource(platform));
    final portal = PortalRepositoryImpl(
      PortalRemoteDataSource(PortalClient(dio: Dio(), tokens: tokens, tenantInQuery: true, localeTag: () => 'en')),
      tokens,
    );

    final crm = await Crm.owner();
    await crm.call(
        'PUT', '/public-profile', {'listed': true, 'name': 'Flutter hall $run', 'kind': 'venues', 'city': 'Porto'});
    await until('e2e in the directory', () async => (await directory.business(tenant)).fold((_) => null, (b) => b));

    final email = 'flutter-prospect-$run@example.test';
    final inbox = await mailbox(email);
    right(
        await accounts.register(name: 'Prospect $run', email: email, password: 'correct horse battery', locale: 'en'));
    right(await accounts.verifyEmail(email, await codeFor(email, inbox)));

    // An inquiry: interested, and the business opens in prospect mode.
    final inquiry = right(await directory.sendInquiry(tenant, message: 'A dinner for 20, from the app.'));
    expect(inquiry.level, LinkLevel.interested);
    final link = await until('the interested link to carry a portal', () async {
      final mine = right(await businesses.myBusinesses());
      return mine.where((l) => l.tenant == tenant && l.portal != null).firstOrNull;
    });
    expect(link.level, LinkLevel.interested);
    expect(link.opens, isTrue);

    // The CRM learns of the inquiry by webhook; until then the token has no
    // contact behind it.
    final me =
        await until('the CRM to know the prospect', () async => (await portal.me(tenant)).fold((_) => null, (m) => m));
    expect(me.relationship, Relationships.prospect);
    expect(me.email, email, reason: "a prospect's name and e-mail are the contact's (docs/32 §11.2)");
    expect(me.isProspect, isTrue);
    var home = right(await GetPortalHomeUseCase(portal)(tenant));
    expect(home.sections, isEmpty, reason: 'no proposal yet: nothing here');
    final gated = left(await portal.events(tenant)) as ApiFailure;
    expect(gated.status, 403);
    expect(gated.code, 'not_a_client');

    // The business writes a proposal for a space and a date, and sends it.
    final contact = await until('the contact from the inquiry', () async {
      final found = (await crm.dio.get<dynamic>('/contacts', queryParameters: {'q': email})).data['data'] as List;
      return found.cast<Map>().where((c) => c['email'] == email).firstOrNull;
    });
    final deal = await until('the deal from the inquiry', () async {
      final found = (await crm.dio.get<dynamic>('/deals', queryParameters: {'contact_id': contact['id']})).data['data'];
      return (found as List).cast<Map>().firstOrNull;
    });
    final dealId = '${deal['id']}';
    // Acceptance moves the deal to a stage that grants the portal.
    final pipelines = ((await crm.call('GET', '/pipelines'))['data']['pipelines'] as List).cast<Map>();
    final pipeline = pipelines.firstWhere((p) => '${p['id']}' == '${deal['pipeline_id']}',
        orElse: () => pipelines.firstWhere((p) => p['is_default'] == true, orElse: () => pipelines.first));
    final stage = (pipeline['stages'] as List)
            .cast<Map>()
            .where((s) => s['grants_portal'] == true && s['is_active'] == true)
            .firstOrNull ??
        (await crm
            .call('POST', '/pipelines/${pipeline['id']}/stages', {'name': 'Client', 'grants_portal': true}))['data'];
    await crm.call('PATCH', '/pipelines/${pipeline['id']}', {'proposal_accepted_stage_id': '${stage['id']}'});

    final space = (await crm.call('POST', '/resources', {'name': 'Proposal hall $run'}))['data'];
    final date = ymd(DateTime.now().add(const Duration(days: 45)));
    final draft = (await crm.call('POST', '/deals/$dealId/proposals', {
      'title': 'Team dinner $run',
      'resource_id': '${space['id']}',
      'starts_on': date,
      'ends_on': date,
      'guests_estimate': 20,
    }))['data'];
    final proposalId = '${draft['id']}';
    await crm.call('PATCH', '/proposals/$proposalId', {
      'tax_rate': 23,
      'terms': 'Terms of the live test $run.',
      'lines': [
        {'kind': 'space', 'description': 'Proposal hall $run', 'quantity': 1, 'unit_price': 1500},
        {'kind': 'custom', 'description': 'Welcome drinks', 'quantity': 20, 'unit_price': 12.5},
        {'kind': 'discount', 'description': 'Opening discount', 'quantity': 1, 'unit_price': 100},
      ],
    });
    await crm.call('POST', '/proposals/$proposalId/send');

    // The prospect's home now lists it, waiting for them; still no events.
    home = right(await GetPortalHomeUseCase(portal)(tenant));
    expect(home.sections.map((s) => s.type), [HomeSection.proposals]);
    expect(home.events, isEmpty);
    final row = home.proposals.firstWhere((p) => p.id == proposalId);
    expect(row.state, ProposalStates.sent);
    expect(row.title, 'Team dinner $run');
    expect(row.total, '2029.50');

    // Reading it: lines, totals, the event, the terms, the PDF.
    var proposal = right(await portal.proposal(tenant, proposalId));
    expect(proposal.lines.map((l) => l.kind),
        [ProposalLineKinds.space, ProposalLineKinds.custom, ProposalLineKinds.discount]);
    expect(proposal.subtotal, '1750.00');
    expect(proposal.discountTotal, '100.00');
    expect(proposal.taxTotal, '379.50');
    expect(proposal.event!.space, 'Proposal hall $run');
    expect(proposal.event!.startsOn, date);
    expect(proposal.event!.guestsEstimate, 20);
    expect(proposal.terms, contains('Terms of the live test $run.'));
    expect(proposal.canAccept, isTrue);
    expect(proposal.canDecline, isTrue);
    expect(proposal.schedule, isNotEmpty, reason: "the tenant's default payment terms");
    expect(proposal.pdfSha256, matches(RegExp(r'^[0-9a-f]{64}$')));
    final pdf = right(await portal.proposalPdf(tenant, proposalId));
    expect(String.fromCharCodes(pdf.take(4)), '%PDF', reason: 'the PDF, fetched with the portal token');

    // Signing a document other than the one shown is refused.
    final changed =
        left(await portal.acceptProposal(tenant, proposalId, signerName: 'Prospect $run', documentSha256: '0' * 64))
            as ApiFailure;
    expect(changed.status, 409);
    expect(changed.code, 'proposal_changed');

    // Accept and sign, as the screen does: the cubit sends the hash shown,
    // and the list of businesses follows the platform until it says client.
    final upgrades = ClientUpgrades();
    final list = MyBusinessesCubit(GetMyBusinessesUseCase(businesses), upgrades: upgrades.stream, pollTimes: 30);
    final cubit = ProposalCubit(
      ref: ProposalRef(tenant, proposalId),
      prospect: true,
      getProposal: GetProposalUseCase(portal),
      acceptProposal: AcceptProposalUseCase(portal),
      declineProposal: DeclineProposalUseCase(portal),
      getPdf: GetProposalPdfUseCase(portal),
      upgrades: upgrades,
    );
    await cubit.load();
    await cubit.accept('Prospect $run');
    expect(cubit.state.effect, isA<ProposalAcceptedEffect>(), reason: '${cubit.state.effect}');
    expect(cubit.state.becameClient, isTrue);
    proposal = cubit.state.proposal!;
    expect(proposal.state, ProposalStates.accepted);
    expect(proposal.acceptance!.signerName, 'Prospect $run');
    expect(proposal.acceptance!.via, AcceptanceVia.portal);
    expect(proposal.canAccept, isFalse);
    expect(proposal.hasSignedPdf, isTrue, reason: 'the signed PDF is ready in the accept response (§11.2)');
    await cubit.close();

    final again = left(await portal.declineProposal(tenant, proposalId)) as ApiFailure;
    expect(again.status, 409);
    expect(again.code, 'proposal_closed');

    // The signed copy.
    final signed = right(await portal.proposalPdf(tenant, proposalId, signed: true));
    expect(String.fromCharCodes(signed.take(4)), '%PDF');

    // A client now: the platform's link follows by webhook.
    await until('the link to say client', () async {
      final mine = list.state.links.where((l) => l.tenant == tenant).firstOrNull;
      return mine?.level == LinkLevel.client ? mine : null;
    });
    await list.close();

    // The CRM says so, and the event is theirs: the space, on the date,
    // confirmed.
    tokens.clear();
    home = right(await GetPortalHomeUseCase(portal)(tenant));
    expect(home.me.relationship, Relationships.client);
    expect(home.proposals.firstWhere((p) => p.id == proposalId).state, ProposalStates.accepted);
    final booking = (await crm.call('GET', '/proposals/$proposalId'))['data']['booking'];
    expect(booking, isNotNull);
    expect(booking['state'], 'confirmed');
    // The proposal held a date, so its payment plan became the event's
    // charges (§11.3 point 10): one per line of the schedule it showed.
    final staffCharges =
        ((await crm.call('GET', '/events/${booking['id']}/charges'))['data']['charges'] as List).cast<Map>();
    expect(staffCharges.map((c) => double.parse('${c['amount']}')),
        proposal.schedule.map((line) => double.parse(line.amount)));
    final event = home.events.firstWhere((e) => e.id == '${booking['id']}');
    expect(event.resourceName, 'Proposal hall $run');
    expect(event.state, 'confirmed');
  }, skip: skip, timeout: const Timeout(Duration(minutes: 4)));
}
