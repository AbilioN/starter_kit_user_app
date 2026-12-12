import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../businesses/domain/entities/business_link.dart';
import '../entities/business.dart';

/// The platform's directory of businesses that opted in (root docs/29 §4.2).
abstract class DirectoryRepository {
  /// Public: works signed out.
  Future<Either<Failure, DirectoryPage>> search({String? query, String? kind, int page = 1});

  /// Public. A business that is not listed is a 404.
  Future<Either<Failure, Business>> business(String tenant);

  /// "Send a message": needs a verified e-mail (403 `email_not_verified`).
  /// The person becomes `interested` (never lowered from `client`).
  Future<Either<Failure, BusinessLink>> sendInquiry(String tenant, {required String message, String? phone});
}
