import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// What the fake server answers.
class FakeReply {
  final int status;
  final Object? body;

  const FakeReply(this.status, [this.body]);
}

typedef FakeHandler = Future<FakeReply> Function(RequestOptions request);

/// A Dio adapter that answers from a function and records every request, so
/// interceptors and clients run exactly as they do against a real server.
class FakeAdapter implements HttpClientAdapter {
  FakeHandler handler;
  final List<RequestOptions> requests = [];

  FakeAdapter(this.handler);

  /// A connection that never reaches the server.
  static Future<FakeReply> offline(RequestOptions request) =>
      throw DioException.connectionError(requestOptions: request, reason: 'offline');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = await handler(options);
    final body = reply.body;
    if (body is Uint8List) {
      // A file (a proposal's PDF), as the server streams it.
      return ResponseBody.fromBytes(body, reply.status, headers: {
        Headers.contentTypeHeader: ['application/pdf'],
      });
    }
    return ResponseBody.fromString(
      reply.body == null ? '' : jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeAdapter adapter, {String baseUrl = 'http://platform.test'}) =>
    Dio(BaseOptions(baseUrl: baseUrl))..httpClientAdapter = adapter;

String? bearerOf(RequestOptions request) {
  final header = request.headers['Authorization'] as String?;
  return header?.startsWith('Bearer ') == true ? header!.substring(7) : null;
}
