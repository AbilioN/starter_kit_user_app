import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/network/api_exception.dart';
import 'package:starter_kit/core/network/platform_client.dart';
import 'package:starter_kit/core/session/session_manager.dart';
import 'package:starter_kit/core/session/session_store.dart';
import 'package:starter_kit/features/portal/data/portal/portal_client.dart';
import 'package:starter_kit/features/portal/data/portal/portal_token_provider.dart';

import '../../helpers/fake_http.dart';

void main() {
  late DateTime now;
  setUp(() => now = DateTime(2027, 1, 1, 12));

  group('PortalTokenProvider', () {
    late int mints;
    late PortalTokenProvider provider;

    setUp(() {
      mints = 0;
      provider = PortalTokenProvider((tenant) async {
        mints++;
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return PortalAccess(
          token: '$tenant-token-$mints',
          expiresAt: now.add(const Duration(minutes: 15)),
          apiBaseUrl: 'http://crm.test/api/portal/v1',
          tenant: tenant,
        );
      }, now: () => now);
    });

    test('reuses a token until shortly before it expires', () async {
      expect((await provider.get('acme')).token, 'acme-token-1');
      now = now.add(const Duration(minutes: 14));
      expect((await provider.get('acme')).token, 'acme-token-1');
      now = now.add(const Duration(seconds: 40)); // inside the 30 s margin
      expect((await provider.get('acme')).token, 'acme-token-2');
      expect(mints, 2);
    });

    test('parallel calls for one business mint once', () async {
      final all = await Future.wait([provider.get('acme'), provider.get('acme'), provider.get('acme')]);
      expect(all.map((a) => a.token).toSet(), {'acme-token-1'});
      expect(mints, 1);
    });

    test('each business has its own token', () async {
      await provider.get('acme');
      await provider.get('globex');
      expect(mints, 2);
    });

    test('invalidating drops only the token that failed', () async {
      final first = await provider.get('acme');
      provider.invalidate('acme', 'something-else');
      expect((await provider.get('acme')).token, first.token);
      provider.invalidate('acme', first.token);
      expect((await provider.get('acme')).token, 'acme-token-2');
    });

    test('clear forgets every business', () async {
      await provider.get('acme');
      provider.clear();
      await provider.get('acme');
      expect(mints, 2);
    });
  });

  group('minting through the platform', () {
    test('POSTs /v1/businesses/{tenant}/portal-token with the session token', () async {
      final adapter = FakeAdapter((request) async {
        return const FakeReply(200, {
          'token': 'portal-1',
          'expires_in': 900,
          'api_base_url': 'http://localhost:8006/api/portal/v1',
          'tenant': 'acme',
        });
      });
      final session = SessionManager(
        store: InMemorySessionStore(SessionTokens(
          accessToken: 'A1',
          refreshToken: 'R1',
          accessExpiresAt: now.add(const Duration(minutes: 15)),
        )),
        refreshDio: fakeDio(adapter),
        now: () => now,
      );
      final client = PlatformApiClient(dio: fakeDio(adapter), session: session);
      final provider = PortalTokenProvider.platform(client, now: () => now);

      final access = await provider.get('acme');

      expect(access.token, 'portal-1');
      expect(access.apiBaseUrl, 'http://localhost:8006/api/portal/v1');
      expect(access.expiresAt, now.add(const Duration(seconds: 900)));
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/businesses/acme/portal-token');
      expect(request.headers['Authorization'], 'Bearer A1');
    });

    test('not_a_client reaches the caller as an ApiException', () async {
      final adapter = FakeAdapter((_) async => const FakeReply(403, {
            'message': 'You are not a client of this business.',
            'code': 'not_a_client',
          }));
      final session = SessionManager(store: InMemorySessionStore(), refreshDio: fakeDio(adapter));
      final provider = PortalTokenProvider.platform(PlatformApiClient(dio: fakeDio(adapter), session: session));
      await expectLater(provider.get('acme'), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'not_a_client')));
    });
  });

  group('PortalClient', () {
    late int mints;
    late FakeAdapter crm;
    late Set<String> accepted;

    PortalClient build({bool tenantInQuery = true}) {
      final provider = PortalTokenProvider((tenant) async {
        mints++;
        return PortalAccess(
          token: 'P$mints',
          expiresAt: now.add(const Duration(minutes: 15)),
          apiBaseUrl: 'http://crm.test/api/portal/v1',
          tenant: tenant,
        );
      }, now: () => now);
      return PortalClient(dio: Dio()..httpClientAdapter = crm, tokens: provider, tenantInQuery: tenantInQuery, localeTag: () => 'fr');
    }

    setUp(() {
      mints = 0;
      accepted = {'P1'};
      crm = FakeAdapter((request) async {
        if (!accepted.contains(bearerOf(request))) {
          return const FakeReply(401, {'message': 'Unauthenticated.'});
        }
        return const FakeReply(200, {
          'success': true,
          'data': {'name': 'Ana'},
        });
      });
    });

    test('calls api_base_url + path with ?tenant= locally, the portal token and the language', () async {
      final body = await build().get('acme', '/me');
      expect(body, {'name': 'Ana'}, reason: 'the { success, data } envelope is unwrapped');
      final request = crm.requests.single;
      expect(request.uri.toString(), 'http://crm.test/api/portal/v1/me?tenant=acme');
      expect(request.headers['Authorization'], 'Bearer P1');
      expect(request.headers['Accept-Language'], 'fr');
    });

    test('the language is read on every call: a switch in the app applies to the next one', () async {
      var chosen = 'en';
      final provider = PortalTokenProvider((tenant) async {
        mints++;
        return PortalAccess(
          token: 'P$mints',
          expiresAt: now.add(const Duration(minutes: 15)),
          apiBaseUrl: 'http://crm.test/api/portal/v1',
          tenant: tenant,
        );
      }, now: () => now);
      final client = PortalClient(
        dio: Dio()..httpClientAdapter = crm,
        tokens: provider,
        tenantInQuery: true,
        localeTag: () => chosen,
      );
      await client.get('acme', '/events/ev1/menu');
      chosen = 'pt';
      await client.get('acme', '/events/ev1/menu');
      expect(crm.requests.map((r) => r.headers['Accept-Language']), ['en', 'pt']);
    });

    test('no ?tenant= when the flag is off (a real subdomain)', () async {
      await build(tenantInQuery: false).get('acme', '/me');
      expect(crm.requests.single.uri.toString(), 'http://crm.test/api/portal/v1/me');
    });

    test('a CRM 401 re-mints once and retries', () async {
      accepted = {'P2'}; // P1 was revoked on the CRM side
      final body = await build().get('acme', '/events');
      expect(body, {'name': 'Ana'});
      expect(mints, 2);
      expect(crm.requests.map(bearerOf), ['P1', 'P2']);
    });

    test('a file comes back as bytes, with the portal token (root docs/32 §5.2)', () async {
      crm.handler = (request) async => FakeReply(200, Uint8List.fromList([37, 80, 68, 70]));
      final bytes = await build().getBytes('acme', '/proposals/pr1/pdf');
      expect(bytes, [37, 80, 68, 70]);
      final request = crm.requests.single;
      expect(request.uri.toString(), 'http://crm.test/api/portal/v1/proposals/pr1/pdf?tenant=acme');
      expect(request.headers['Authorization'], 'Bearer P1');
      expect(request.headers['Accept'], contains('application/pdf'));
    });

    test('a refused file download still reads its JSON error', () async {
      crm.handler = (_) async => const FakeReply(403, {'message': 'Not a client.', 'code': 'not_a_client'});
      await expectLater(
        build().getBytes('acme', '/proposals/pr1/signed-pdf'),
        throwsA(
            isA<ApiException>().having((e) => e.status, 'status', 403).having((e) => e.code, 'code', 'not_a_client')),
      );
    });

    test('a second 401 is given up on, not looped', () async {
      accepted = {};
      await expectLater(
        build().get('acme', '/events'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
      expect(mints, 2);
      expect(crm.requests, hasLength(2));
    });

    test('a bare (unwrapped) answer passes through as is', () async {
      crm.handler = (_) async => const FakeReply(200, [
            {'id': 'e1'},
          ]);
      expect(await build().get('acme', '/events'), [
        {'id': 'e1'},
      ]);
    });

    test('a refusal carries the CRM message, code and data', () async {
      crm.handler = (_) async => const FakeReply(409, {
            'success': false,
            'message': 'Some guests lose their seats.',
            'code': 'unseat_required',
            'data': {
              'guests': [
                {'guest_id': 'g1', 'name': 'Ana', 'seat_id': 't1.s1'},
              ],
            },
          });
      await expectLater(
        build().put('acme', '/events/ev1/plan', const {}),
        throwsA(isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.code, 'code', 'unseat_required')
            .having((e) => e.data?['guests'], 'guests', isA<List>())),
      );
    });
  });
}
