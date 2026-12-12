import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/network/api_exception.dart';
import 'package:starter_kit/core/network/platform_client.dart';
import 'package:starter_kit/core/session/session_manager.dart';
import 'package:starter_kit/core/session/session_store.dart';

import '../../helpers/fake_http.dart';

/// A platform that rotates refresh tokens and, like the real one, treats a
/// refresh token presented twice as theft: the whole chain is revoked.
class FakePlatform {
  int generation = 1;
  final Set<String> liveRefresh = {'R1'};
  final List<String> presentedRefresh = [];
  int refreshCalls = 0;
  bool revoked = false;

  /// Refuse every access token, however fresh.
  bool rejectAll = false;
  Duration refreshDelay = Duration.zero;

  String get validAccess => 'A$generation';

  Future<FakeReply> handle(RequestOptions request) async {
    if (request.path == '/v1/auth/refresh') {
      refreshCalls++;
      final presented = (request.data as Map)['refresh_token'] as String;
      presentedRefresh.add(presented);
      await Future<void>.delayed(refreshDelay);
      if (revoked || !liveRefresh.remove(presented)) {
        revoked = true;
        liveRefresh.clear();
        return const FakeReply(401, {'message': 'This session was ended for safety.', 'code': 'refresh_token_reused'});
      }
      generation++;
      liveRefresh.add('R$generation');
      return FakeReply(200, {
        'access_token': 'A$generation',
        'refresh_token': 'R$generation',
        'expires_in': 900,
        'account': {'id': 'acc_1', 'name': 'Ana', 'email': 'ana@example.test', 'email_verified': true, 'locale': 'en'},
      });
    }
    if (request.path == '/v1/public') {
      return FakeReply(200, {'auth': request.headers['Authorization']});
    }
    if (rejectAll || bearerOf(request) != validAccess) {
      return const FakeReply(401, {'message': 'Unauthenticated.', 'code': 'token_expired'});
    }
    return FakeReply(200, {'ok': true, 'token': bearerOf(request)});
  }
}

void main() {
  late FakePlatform platform;
  late FakeAdapter adapter;
  late InMemorySessionStore store;
  late SessionManager session;
  late PlatformApiClient client;
  late DateTime now;
  late List<void> expirations;
  late StreamSubscription<void> sub;

  SessionTokens tokens(String access, String refresh, {Duration ttl = const Duration(minutes: 15)}) =>
      SessionTokens(accessToken: access, refreshToken: refresh, accessExpiresAt: now.add(ttl));

  setUp(() {
    now = DateTime(2027, 1, 1, 12);
    platform = FakePlatform();
    adapter = FakeAdapter(platform.handle);
    store = InMemorySessionStore(tokens('A1', 'R1'));
    session = SessionManager(store: store, refreshDio: fakeDio(adapter), now: () => now);
    client = PlatformApiClient(dio: fakeDio(adapter), session: session, localeTag: () => 'pt');
    expirations = [];
    sub = session.expired.listen(expirations.add);
  });

  tearDown(() => sub.cancel());

  test('sends the access token, the language and JSON accept headers', () async {
    final body = await client.get('/v1/me');
    expect(body, {'ok': true, 'token': 'A1'});
    final request = adapter.requests.single;
    expect(request.headers['Authorization'], 'Bearer A1');
    expect(request.headers['Accept-Language'], 'pt');
    expect(request.headers['Accept'], 'application/json');
  });

  test('a public call carries no token', () async {
    final body = await client.get('/v1/public', auth: false);
    expect((body as Map)['auth'], isNull);
  });

  test('a 401 refreshes once, stores the rotated pair and retries', () async {
    platform.generation = 2; // A1 is no longer accepted
    platform.liveRefresh
      ..clear()
      ..add('R1');
    final body = await client.get('/v1/me');

    expect(body, {'ok': true, 'token': 'A3'});
    expect(platform.refreshCalls, 1);
    expect(store.tokens?.accessToken, 'A3');
    expect(store.tokens?.refreshToken, 'R3');
    expect(adapter.requests.map((r) => r.path), ['/v1/me', '/v1/auth/refresh', '/v1/me']);
    expect(expirations, isEmpty);
  });

  test('the NEW refresh token is the one sent next time', () async {
    platform.generation = 2;
    platform.liveRefresh
      ..clear()
      ..add('R1');
    await client.get('/v1/me'); // R1 -> R3
    expect(store.tokens?.refreshToken, 'R3');

    // The access token dies again; the second refresh must present R3.
    platform.generation = 4;
    platform.liveRefresh
      ..clear()
      ..add('R3');
    final body = await client.get('/v1/me');

    expect(body, {'ok': true, 'token': 'A5'});
    expect(platform.presentedRefresh, ['R1', 'R3']);
    expect(platform.revoked, isFalse);
    expect(store.tokens?.refreshToken, 'R5');
  });

  test('a session restored from storage refreshes with the stored token', () async {
    // A new manager, as after an app restart, reading the store.
    final restarted = SessionManager(store: store, refreshDio: fakeDio(adapter), now: () => now);
    store.tokens = tokens('A1', 'R1');
    platform.generation = 2;
    expect(await restarted.refresh(), isTrue);
    expect(platform.presentedRefresh, ['R1']);
    expect(store.tokens?.refreshToken, 'R3');
  });

  test('concurrent 401s share ONE refresh (a second would be reuse)', () async {
    platform.generation = 2;
    platform.liveRefresh
      ..clear()
      ..add('R1');
    platform.refreshDelay = const Duration(milliseconds: 30);

    final results = await Future.wait([
      client.get('/v1/me'),
      client.get('/v1/businesses'),
      client.get('/v1/me'),
    ]);

    expect(platform.refreshCalls, 1);
    expect(platform.revoked, isFalse);
    expect(results.every((r) => (r as Map)['token'] == 'A3'), isTrue);
    expect(store.tokens?.refreshToken, 'R3');
  });

  test('refresh calls made at once are single-flight', () async {
    platform.refreshDelay = const Duration(milliseconds: 20);
    final answers = await Future.wait([session.refresh(), session.refresh(), session.refresh()]);
    expect(answers, [true, true, true]);
    expect(platform.refreshCalls, 1);
  });

  test('an access token about to expire is refreshed before the request leaves', () async {
    store.tokens = tokens('A1', 'R1', ttl: const Duration(seconds: 10));
    final fresh = SessionManager(store: store, refreshDio: fakeDio(adapter), now: () => now);
    final freshClient = PlatformApiClient(dio: fakeDio(adapter), session: fresh);
    platform.generation = 1;

    final body = await freshClient.get('/v1/me');

    expect(body, {'ok': true, 'token': 'A2'});
    expect(adapter.requests.map((r) => r.path), ['/v1/auth/refresh', '/v1/me']);
  });

  test('a refused refresh ends the session and reports it once', () async {
    platform.generation = 2;
    platform.liveRefresh.clear(); // R1 was already used elsewhere

    await expectLater(
      client.get('/v1/me'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
    );
    await Future<void>.delayed(Duration.zero);

    expect(store.tokens, isNull);
    expect(await session.hasSession, isFalse);
    expect(expirations, hasLength(1));
  });

  test('still 401 after a successful refresh: the session is over, no loop', () async {
    platform.rejectAll = true; // nothing the refresh returns is accepted
    platform.liveRefresh
      ..clear()
      ..add('R1');

    await expectLater(client.get('/v1/me'), throwsA(isA<ApiException>()));
    await Future<void>.delayed(Duration.zero);

    expect(platform.refreshCalls, 1);
    expect(adapter.requests.where((r) => r.path == '/v1/me'), hasLength(2));
    expect(store.tokens, isNull);
    expect(expirations, hasLength(1));
  });

  test('offline during a refresh keeps the session', () async {
    final offline = FakeAdapter(FakeAdapter.offline);
    final manager = SessionManager(store: store, refreshDio: fakeDio(offline), now: () => now);

    expect(await manager.refresh(), isFalse);
    expect(store.tokens?.refreshToken, 'R1');
    expect(await manager.hasSession, isTrue);
  });

  test('a 5xx or 429 on refresh keeps the session', () async {
    for (final status in [500, 503, 429]) {
      final failing = FakeAdapter((_) async => FakeReply(status, {'message': 'busy', 'code': 'too_many_requests'}));
      final manager = SessionManager(store: store, refreshDio: fakeDio(failing), now: () => now);
      expect(await manager.refresh(), isFalse, reason: '$status');
      expect(store.tokens?.refreshToken, 'R1', reason: '$status');
    }
  });

  test('a refresh answer without tokens ends the session', () async {
    final broken = FakeAdapter((_) async => const FakeReply(200, {'account': {}}));
    final manager = SessionManager(store: store, refreshDio: fakeDio(broken), now: () => now);
    expect(await manager.refresh(), isFalse);
    expect(store.tokens, isNull);
  });

  test('no session: a 401 is passed through without a refresh', () async {
    store.tokens = null;
    final empty = SessionManager(store: store, refreshDio: fakeDio(adapter), now: () => now);
    final anonymous = PlatformApiClient(dio: fakeDio(adapter), session: empty);
    await expectLater(anonymous.get('/v1/me'), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'token_expired')));
    expect(platform.refreshCalls, 0);
  });

  test('errors carry the server message and code', () async {
    final failing = FakeAdapter((_) async => const FakeReply(422, {
          'message': 'The given data was invalid.',
          'code': 'validation_failed',
          'errors': {
            'email': ['The email must be a valid address.'],
          },
        }));
    final c = PlatformApiClient(dio: fakeDio(failing), session: session);
    await expectLater(
      c.post('/v1/auth/register', body: const {}, auth: false),
      throwsA(isA<ApiException>()
          .having((e) => e.status, 'status', 422)
          .having((e) => e.code, 'code', 'validation_failed')
          .having((e) => e.fieldErrors['email'], 'email', 'The email must be a valid address.')),
    );
  });

  test('a connection failure is a network error', () async {
    final c = PlatformApiClient(dio: fakeDio(FakeAdapter(FakeAdapter.offline)), session: session);
    await expectLater(
      c.get('/v1/directory', auth: false),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', ApiException.networkCode)),
    );
  });
}
