import 'dart:async';

import 'package:dio/dio.dart';

import '../network/api_exception.dart';
import 'session_store.dart';

/// Owns the platform session: the current token pair, its refresh, and the
/// moment it ends (root docs/29 §3.1, §6 "Tokens on the client").
///
/// Two rules shape it:
///
/// - **One refresh at a time.** The refresh token is rotated on every use and
///   reusing an old one revokes the whole chain. Two requests failing with 401
///   at the same moment must therefore share ONE refresh call — a second call
///   with the same token would sign the person out everywhere. [refresh] is
///   single-flight for that reason.
/// - **The new pair is stored before it is used.** If the app dies right after
///   a refresh, the token on disk is the one the platform now expects.
class SessionManager {
  final SessionStore _store;
  final Dio _refreshDio;
  final DateTime Function() _now;

  /// How early an access token is refreshed before it expires, so a request
  /// does not leave with a token that dies on the way.
  static const Duration expiryMargin = Duration(seconds: 30);

  SessionTokens? _tokens;
  bool _loaded = false;
  Future<bool>? _refreshing;
  final StreamController<void> _expired = StreamController<void>.broadcast();

  /// [refreshDio] must carry the platform's base URL and NO session
  /// interceptor: the refresh call must never trigger another refresh.
  SessionManager({
    required SessionStore store,
    required Dio refreshDio,
    DateTime Function()? now,
  })  : _store = store,
        _refreshDio = refreshDio,
        _now = now ?? DateTime.now;

  /// Fires once each time the session ends without the person asking.
  Stream<void> get expired => _expired.stream;

  Future<void> load() async {
    if (_loaded) return;
    _tokens = await _store.read();
    _loaded = true;
  }

  Future<bool> get hasSession async {
    await load();
    return _tokens != null;
  }

  /// The access token as it is now, without refreshing.
  String? get currentAccessToken => _tokens?.accessToken;

  /// The refresh token as it is now: what logout sends.
  String? get currentRefreshToken => _tokens?.refreshToken;

  /// Starts a session from a verify or login answer.
  Future<void> establish(SessionTokens tokens) async {
    _tokens = tokens;
    _loaded = true;
    await _store.write(tokens);
  }

  /// An access token fit to send: refreshed first when it is about to expire.
  /// Null when there is no session.
  Future<String?> validAccessToken() async {
    await load();
    final tokens = _tokens;
    if (tokens == null) return null;
    if (tokens.accessExpiresAt.subtract(expiryMargin).isAfter(_now())) {
      return tokens.accessToken;
    }
    await refresh();
    return _tokens?.accessToken;
  }

  /// Exchanges the refresh token for a new pair. Single-flight: callers that
  /// arrive while a refresh is running wait for it instead of starting one.
  ///
  /// Answers true when a new pair is stored. When the platform refuses the
  /// refresh token the session is over: it is forgotten and [expired] fires.
  /// When the platform could not be reached the session is kept — being
  /// offline is not a reason to sign someone out — and this answers false.
  Future<bool> refresh() {
    final running = _refreshing;
    if (running != null) return running;
    final future = _doRefresh();
    _refreshing = future;
    return future.whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    await load();
    final refreshToken = _tokens?.refreshToken;
    if (refreshToken == null) return false;

    try {
      final response = await _refreshDio.post<dynamic>(
        '/v1/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      final body = response.data;
      if (body is! Map) throw const FormatException('Refresh answered no object');
      final tokens = SessionTokens.fromJson(Map<String, dynamic>.from(body), _now());
      // The rotated refresh token replaces the old one BEFORE anything else:
      // the old one is now a theft signal if it is ever sent again.
      await establish(tokens);
      return true;
    } on DioException catch (e) {
      final error = ApiException.fromDio(e);
      final status = error.status;
      if (status != null && status >= 400 && status < 500 && status != 408 && status != 429) {
        await expire();
      }
      return false;
    } on FormatException {
      await expire();
      return false;
    }
  }

  /// Ends the session because the platform no longer accepts it.
  Future<void> expire() async {
    final had = _tokens != null;
    await clear();
    if (had) _expired.add(null);
  }

  /// Forgets the session on this device.
  Future<void> clear() async {
    _tokens = null;
    _loaded = true;
    await _store.clear();
  }

  Future<void> dispose() => _expired.close();
}
