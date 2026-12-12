import 'package:dartz/dartz.dart';

import '../network/api_exception.dart';
import 'failures.dart';

/// Runs a data-layer call and turns whatever it throws into a [Failure].
///
/// Repositories wrap every remote call in this, which is what keeps the rule
/// "a raw exception never reaches a bloc" true without a try/catch per method.
Future<Either<Failure, T>> guardApi<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } on ApiException catch (e) {
    return Left(ApiFailure(
      e.message,
      status: e.status,
      code: e.code,
      data: e.data,
      fieldErrors: e.fieldErrors,
    ));
  } on FormatException catch (e) {
    // An answer that does not have the contract's shape.
    return Left(ApiFailure(e.message, code: 'bad_response'));
  } catch (e) {
    return Left(ServerFailure('$e'));
  }
}
