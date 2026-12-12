import 'dart:math' as math;

import '../../../../core/network/platform_client.dart';
import '../../../businesses/data/models/business_link_model.dart';
import '../models/business_model.dart';

class DirectoryRemoteDataSource {
  final PlatformApiClient _client;
  final math.Random _random;

  DirectoryRemoteDataSource(this._client, [math.Random? random]) : _random = random ?? math.Random.secure();

  Future<DirectoryPageModel> search({String? query, String? kind, int page = 1}) async {
    final body = await _client.get(
      '/v1/directory',
      query: {
        if (query != null && query.isNotEmpty) 'q': query,
        if (kind != null && kind.isNotEmpty) 'kind': kind,
        'page': page,
      },
      auth: false,
    );
    return DirectoryPageModel.fromJson(body);
  }

  Future<BusinessModel> business(String tenant) async {
    final body = await _client.get('/v1/directory/${Uri.encodeComponent(tenant)}', auth: false);
    final json = body is Map && body['data'] is Map ? body['data'] : body;
    return BusinessModel.fromJson(json, fallbackTenant: tenant);
  }

  /// [idempotencyKey] lets a retry of the same message (a timeout, a double
  /// tap) be answered with the first result instead of opening a second deal.
  Future<BusinessLinkModel> sendInquiry(
    String tenant, {
    required String message,
    String? phone,
    String? idempotencyKey,
  }) async {
    final body = await _client.post(
      '/v1/directory/${Uri.encodeComponent(tenant)}/inquiries',
      body: {'message': message, if (phone != null) 'phone': phone},
      headers: {'Idempotency-Key': idempotencyKey ?? newIdempotencyKey()},
    );
    return BusinessLinkModel.fromJson(body);
  }

  String newIdempotencyKey() {
    const hex = '0123456789abcdef';
    return List.generate(32, (_) => hex[_random.nextInt(16)]).join();
  }
}
