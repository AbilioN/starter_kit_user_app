import 'package:dartz/dartz.dart';

import '../../../../core/error/api_guard.dart';
import '../../../../core/error/failures.dart';
import '../../../businesses/domain/entities/business_link.dart';
import '../../domain/entities/business.dart';
import '../../domain/repositories/directory_repository.dart';
import '../datasources/directory_remote_data_source.dart';

class DirectoryRepositoryImpl implements DirectoryRepository {
  final DirectoryRemoteDataSource _remote;

  /// The key of the inquiry being sent, kept until it succeeds: pressing
  /// "Send" again after a timeout repeats the same request, not a new one.
  final Map<String, String> _pendingKeys = {};

  DirectoryRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, DirectoryPage>> search({String? query, String? kind, int page = 1}) =>
      guardApi(() => _remote.search(query: query, kind: kind, page: page));

  @override
  Future<Either<Failure, Business>> business(String tenant) => guardApi(() => _remote.business(tenant));

  @override
  Future<Either<Failure, BusinessLink>> sendInquiry(String tenant, {required String message, String? phone}) async {
    final fingerprint = '$tenant\n$message\n${phone ?? ''}';
    final key = _pendingKeys.putIfAbsent(fingerprint, _remote.newIdempotencyKey);
    final result = await guardApi(
      () => _remote.sendInquiry(tenant, message: message, phone: phone, idempotencyKey: key),
    );
    result.fold(
      (failure) {
        // A refusal is final; only a request that may not have arrived keeps
        // its key for the retry.
        if (failure is! ApiFailure || !failure.isNetwork) _pendingKeys.remove(fingerprint);
      },
      (_) => _pendingKeys.remove(fingerprint),
    );
    return result;
  }
}
