// Read-only checks against a running platform API. Skipped unless E2E_LIVE
// is set (E2E_PLATFORM_URL overrides http://localhost:8010):
//
//   E2E_LIVE=1 flutter test test/live
//
// Nothing here creates data: every call is a read or a refusal.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/core/network/api_exception.dart';
import 'package:starter_kit/core/network/platform_client.dart';
import 'package:starter_kit/core/session/session_manager.dart';
import 'package:starter_kit/core/session/session_store.dart';
import 'package:starter_kit/features/account/data/datasources/account_remote_data_source.dart';
import 'package:starter_kit/features/account/data/repositories/account_repository_impl.dart';
import 'package:starter_kit/features/businesses/data/datasources/businesses_remote_data_source.dart';
import 'package:starter_kit/features/businesses/data/repositories/businesses_repository_impl.dart';
import 'package:starter_kit/features/directory/data/datasources/directory_remote_data_source.dart';
import 'package:starter_kit/features/directory/data/repositories/directory_repository_impl.dart';

void main() {
  final env = Platform.environment;
  final url = env['E2E_PLATFORM_URL'] ?? 'http://localhost:8010';
  final skip = env['E2E_LIVE'] == null ? 'set E2E_LIVE=1 to run against a live platform' : null;

  late InMemorySessionStore store;
  late SessionManager session;
  late PlatformApiClient client;

  setUp(() {
    Dio dio() => Dio(BaseOptions(baseUrl: url));
    store = InMemorySessionStore();
    session = SessionManager(store: store, refreshDio: dio());
    client = PlatformApiClient(dio: dio(), session: session);
  });

  String? codeOf(Failure f) => f is ApiFailure ? f.code : null;

  test('the directory parses', () async {
    final repo = DirectoryRepositoryImpl(DirectoryRemoteDataSource(client));
    final page = await repo.search(page: 1);
    expect(page.isRight(), isTrue, reason: '$page');
  }, skip: skip);

  test('an unknown business is business_not_found', () async {
    final repo = DirectoryRepositoryImpl(DirectoryRemoteDataSource(client));
    final result = await repo.business('no-such-business-0000');
    expect(result.fold(codeOf, (_) => null), 'business_not_found');
  }, skip: skip);

  test('wrong credentials are invalid_credentials', () async {
    final repo = AccountRepositoryImpl(AccountRemoteDataSource(client, session), session);
    final result = await repo.signIn('nobody-${DateTime.now().millisecondsSinceEpoch}@example.invalid', 'not-the-password');
    expect(result.fold(codeOf, (_) => null), 'invalid_credentials');
  }, skip: skip);

  test('a refresh token the platform does not know ends the session', () async {
    await session.establish(SessionTokens(
      accessToken: 'not-a-jwt',
      refreshToken: 'not-a-refresh-token',
      accessExpiresAt: DateTime.now().add(const Duration(minutes: 15)),
    ));
    final expired = session.expired.first;
    // /v1/me answers 401 to the bogus access token; the refresh is refused.
    await expectLater(client.get('/v1/me'), throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)));
    await expired;
    expect(store.tokens, isNull);
  }, skip: skip);

  test('an unknown invitation is invitation_not_found', () async {
    final repo = BusinessesRepositoryImpl(BusinessesRemoteDataSource(client));
    final result = await repo.invitation('AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA');
    expect(result.fold(codeOf, (_) => null), 'invitation_not_found');
  }, skip: skip);
}
