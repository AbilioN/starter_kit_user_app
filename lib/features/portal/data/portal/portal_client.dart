import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import 'portal_token_provider.dart';

/// Calls one business's CRM portal API (root docs/29 §5.7) with a portal
/// token from the [PortalTokenProvider].
///
/// - The URL is `${api_base_url}${path}`, plus `?tenant=<subdomain>` when
///   [tenantInQuery] is on (local stacks, where the CRM is not reached by
///   subdomain).
/// - A 401 from the CRM means the portal token is no longer good (expired
///   early, keys rotated): it is minted again ONCE and the call repeated. A
///   second 401 is reported, never retried in a loop.
/// - The CRM's `{ success, data }` envelope is unwrapped when present.
class PortalClient {
  final Dio _dio;
  final PortalTokenProvider _tokens;
  final bool tenantInQuery;
  final String Function() _localeTag;

  PortalClient({
    required Dio dio,
    required PortalTokenProvider tokens,
    required this.tenantInQuery,
    String Function()? localeTag,
  })  : _dio = dio,
        _tokens = tokens,
        _localeTag = localeTag ?? (() => 'en');

  Future<dynamic> get(String tenant, String path) => _send(tenant, 'GET', path);

  Future<dynamic> post(String tenant, String path, Object? body) => _send(tenant, 'POST', path, body: body);

  Future<dynamic> put(String tenant, String path, Object? body) => _send(tenant, 'PUT', path, body: body);

  Future<dynamic> patch(String tenant, String path, Object? body) => _send(tenant, 'PATCH', path, body: body);

  Future<dynamic> delete(String tenant, String path) => _send(tenant, 'DELETE', path);

  /// A file the CRM streams (a proposal's PDF), as bytes, with the same
  /// token and retry as every other call.
  Future<List<int>> getBytes(String tenant, String path) async =>
      (await _send(tenant, 'GET', path, bytes: true)) as List<int>;

  Future<dynamic> _send(String tenant, String method, String path, {Object? body, bool bytes = false}) async {
    var access = await _access(tenant);
    try {
      return await _call(access, method, path, body, bytes);
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) throw ApiException.fromDio(_readableError(e));
    }

    _tokens.invalidate(tenant, access.token);
    access = await _access(tenant);
    try {
      return await _call(access, method, path, body, bytes);
    } on DioException catch (e) {
      throw ApiException.fromDio(_readableError(e));
    }
  }

  /// A refused file download carries its JSON error as bytes: decoded, so
  /// the refusal reads like any other.
  static DioException _readableError(DioException e) {
    final response = e.response;
    final data = response?.data;
    if (response == null || data is! List<int>) return e;
    try {
      response.data = jsonDecode(utf8.decode(data));
    } catch (_) {
      response.data = null;
    }
    return e;
  }

  Future<PortalAccess> _access(String tenant) async {
    try {
      return await _tokens.get(tenant);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<dynamic> _call(PortalAccess access, String method, String path, Object? body, bool bytes) async {
    final response = await _dio.request<dynamic>(
      '${access.apiBaseUrl}$path',
      data: body,
      queryParameters: tenantInQuery ? {'tenant': access.tenant} : null,
      options: Options(
        method: method,
        responseType: bytes ? ResponseType.bytes : null,
        headers: {
          'Authorization': 'Bearer ${access.token}',
          'Accept': bytes ? 'application/pdf, application/json' : 'application/json',
          'Accept-Language': _localeTag(),
        },
      ),
    );
    return bytes ? response.data as List<int> : unwrapEnvelope(response.data);
  }
}
