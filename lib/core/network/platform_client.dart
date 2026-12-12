import 'package:dio/dio.dart';

import '../session/session_manager.dart';
import 'api_exception.dart';

/// The HTTP client for the platform API (root docs/29 §4.2).
///
/// Every call carries the session's access token unless it is marked public.
/// A 401 on an authenticated call is answered by refreshing the session ONCE
/// and repeating the request; a second 401, or a refused refresh, ends the
/// session (the [SessionManager] then tells the app to sign the person out).
///
/// Answers are returned decoded; errors are thrown as [ApiException] only.
class PlatformApiClient {
  final Dio _dio;
  final SessionManager _session;

  /// Read on every request, so a change of language reaches the next call.
  final String Function() _localeTag;

  PlatformApiClient({
    required Dio dio,
    required SessionManager session,
    String Function()? localeTag,
  })  : _dio = dio,
        _session = session,
        _localeTag = localeTag ?? (() => 'en') {
    _dio.interceptors.add(PlatformSessionInterceptor(_dio, _session, _localeTag));
  }

  Dio get dio => _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? query, bool auth = true}) =>
      _send('GET', path, query: query, auth: auth);

  Future<dynamic> post(
    String path, {
    Object? body,
    bool auth = true,
    Map<String, String>? headers,
  }) =>
      _send('POST', path, body: body, auth: auth, headers: headers);

  Future<dynamic> patch(String path, {Object? body, bool auth = true}) =>
      _send('PATCH', path, body: body, auth: auth);

  Future<dynamic> delete(String path, {Object? body, bool auth = true}) =>
      _send('DELETE', path, body: body, auth: auth);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool auth = true,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: headers,
          extra: {PlatformSessionInterceptor.authKey: auth},
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

/// Attaches the access token and recovers from one 401 by refreshing.
///
/// Public so the token tests can drive it through a fake HTTP adapter.
class PlatformSessionInterceptor extends Interceptor {
  static const authKey = 'platform_auth';
  static const _sentTokenKey = 'platform_sent_token';
  static const _retriedKey = 'platform_retried';

  final Dio _dio;
  final SessionManager _session;
  final String Function() _localeTag;

  PlatformSessionInterceptor(this._dio, this._session, this._localeTag);

  bool _wantsAuth(RequestOptions options) => options.extra[authKey] != false;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['Accept'] = 'application/json';
    options.headers['Accept-Language'] = _localeTag();
    if (_wantsAuth(options)) {
      final token = await _session.validAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        options.headers.remove('Authorization');
      }
      options.extra[_sentTokenKey] = token;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || !_wantsAuth(options)) {
      return handler.next(err);
    }

    final sent = options.extra[_sentTokenKey] as String?;
    if (sent == null) {
      // Nobody was signed in: there is nothing to refresh.
      return handler.next(err);
    }

    if (options.extra[_retriedKey] == true) {
      // Still unauthorised with a fresh token: the session is not coming back.
      await _session.expire();
      return handler.next(err);
    }

    // Another request may already have refreshed while this one was in
    // flight; then the new token is simply used, without a second refresh
    // (which would reuse a rotated refresh token and revoke the chain).
    final current = _session.currentAccessToken;
    final refreshed = (current != null && current != sent) ? true : await _session.refresh();
    if (!refreshed) return handler.next(err);

    options.extra[_retriedKey] = true;
    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
