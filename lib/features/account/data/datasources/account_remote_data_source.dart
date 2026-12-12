import '../../../../core/network/platform_client.dart';
import '../../../../core/session/session_manager.dart';
import '../../../../core/session/session_store.dart';
import '../../../../core/utils/json_read.dart';
import '../models/account_model.dart';

/// The platform's `/v1/auth/*` and `/v1/me` endpoints (root docs/29 §4.2).
///
/// Verify and login answer with a token pair; this class hands it to the
/// [SessionManager] before returning the account, so a signed-in account
/// always has its session stored.
class AccountRemoteDataSource {
  final PlatformApiClient _client;
  final SessionManager _session;
  final DateTime Function() _now;

  AccountRemoteDataSource(this._client, this._session, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  Future<AccountModel> signIn(String email, String password) async {
    final body = await _client.post(
      '/v1/auth/login',
      body: {'email': email, 'password': password},
      auth: false,
    );
    return _startSession(body);
  }

  Future<AccountModel> register({
    required String name,
    required String email,
    required String password,
    required String locale,
  }) async {
    final body = await _client.post(
      '/v1/auth/register',
      body: {'name': name, 'email': email, 'password': password, 'locale': locale},
      auth: false,
    );
    final json = asMap(body, 'register answer');
    return AccountModel.fromJson(json['account'] ?? json);
  }

  Future<AccountModel> verify(String email, String code) async {
    final body = await _client.post(
      '/v1/auth/verify',
      body: {'email': email, 'code': code},
      auth: false,
    );
    return _startSession(body);
  }

  Future<void> resend(String email) =>
      _client.post('/v1/auth/resend', body: {'email': email}, auth: false);

  Future<void> forgot(String email) =>
      _client.post('/v1/auth/forgot', body: {'email': email}, auth: false);

  Future<void> reset(String email, String code, String password) => _client.post(
        '/v1/auth/reset',
        body: {'email': email, 'code': code, 'password': password},
        auth: false,
      );

  Future<AccountModel> me() async => AccountModel.fromJson(await _client.get('/v1/me'));

  Future<AccountModel> updateMe({String? name, String? locale}) async {
    final body = await _client.patch('/v1/me', body: {
      if (name != null) 'name': name,
      if (locale != null) 'locale': locale,
    });
    return AccountModel.fromJson(body);
  }

  /// Best effort: the session is forgotten locally whatever happens here.
  Future<void> logout() async {
    final refresh = _session.currentRefreshToken;
    if (refresh == null) return;
    await _client.post('/v1/auth/logout', body: {'refresh_token': refresh});
  }

  Future<AccountModel> _startSession(dynamic body) async {
    final json = asMap(body, 'session answer');
    final tokens = SessionTokens.fromJson(json, _now());
    await _session.establish(tokens);
    return AccountModel.fromJson(json['account']);
  }
}
