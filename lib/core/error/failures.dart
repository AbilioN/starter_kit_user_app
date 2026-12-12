import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  
  const Failure(this.message);
  
  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// A refusal from the platform or the CRM, with its machine-readable `code`
/// (root docs/29 §3.1) so a screen can react to the reason rather than parse
/// the message: `invalid_credentials`, `email_not_verified`, `unseat_required`.
class ApiFailure extends Failure {
  /// HTTP status, or null when nothing answered.
  final int? status;
  final String? code;

  /// The 409 payload (`guests`, `seats`, `version`…), when there is one.
  final Map<String, dynamic>? data;

  /// One message per field, from a 422.
  final Map<String, String> fieldErrors;

  const ApiFailure(
    super.message, {
    this.status,
    this.code,
    this.data,
    this.fieldErrors = const {},
  });

  bool get isNetwork => code == 'network';

  @override
  List<Object> get props => [message, status ?? 0, code ?? '', fieldErrors];
}