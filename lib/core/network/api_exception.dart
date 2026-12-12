import 'dart:convert';

import 'package:dio/dio.dart';

/// An error answer from the platform or the CRM, already parsed.
///
/// Both sides answer errors as `{ "message": "...", "code": "<snake_case>" }`
/// (root docs/29 §3.1); the CRM's 409s add `data` with what is in the way, and
/// its 422s add `errors` keyed by field. Data sources throw this and nothing
/// else, and repositories turn it into an `ApiFailure`, so a raw
/// [DioException] never reaches a bloc.
class ApiException implements Exception {
  /// The HTTP status, or null when no answer arrived at all.
  final int? status;

  /// The server's own message (already in the person's language when the
  /// server knows it), or an empty string.
  final String message;

  /// The machine-readable reason, such as `invalid_credentials`. `network`
  /// when the server could not be reached.
  final String? code;

  /// The 409 payload: `{ guests }`, `{ seats }`, `{ version, updated_by }`.
  final Map<String, dynamic>? data;

  /// The 422 field errors, flattened to one message per field.
  final Map<String, String> fieldErrors;

  const ApiException({
    required this.status,
    required this.message,
    this.code,
    this.data,
    this.fieldErrors = const {},
  });

  static const String networkCode = 'network';

  bool get isNetwork => code == networkCode;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response == null) {
      return ApiException(status: null, message: e.message ?? '', code: networkCode);
    }
    return ApiException.fromResponse(response.statusCode, response.data);
  }

  /// Parses an error body, whatever shape it arrived in. A body that is not
  /// JSON still yields an exception with the status, so a proxy's HTML error
  /// page never becomes a crash.
  factory ApiException.fromResponse(int? status, dynamic body) {
    var parsed = body;
    if (parsed is String && parsed.isNotEmpty) {
      try {
        parsed = jsonDecode(parsed);
      } catch (_) {
        // Not JSON: keep the status, drop the body.
      }
    }

    if (parsed is! Map) {
      return ApiException(status: status, message: '');
    }

    final map = Map<String, dynamic>.from(parsed);
    final data = map['data'];
    final errors = <String, String>{};
    final rawErrors = map['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        final first = value is List && value.isNotEmpty ? value.first : value;
        if (first != null) errors['$key'] = '$first';
      });
    }

    return ApiException(
      status: status,
      message: map['message'] is String ? map['message'] as String : '',
      code: map['code'] is String ? map['code'] as String : null,
      data: data is Map ? Map<String, dynamic>.from(data) : null,
      fieldErrors: errors,
    );
  }

  @override
  String toString() => 'ApiException($status, $code, $message)';
}

/// Unwraps the CRM's `{ success, data }` envelope when a body carries one.
///
/// The platform answers bare JSON; the CRM's admin API wraps it. The portal
/// API's shapes in docs/29 §5.7 are written bare, so both are accepted: a map
/// with `success` and `data` keys is unwrapped, anything else is returned as
/// it came.
dynamic unwrapEnvelope(dynamic body) {
  if (body is Map && body.containsKey('success') && body.containsKey('data')) {
    return body['data'];
  }
  return body;
}
