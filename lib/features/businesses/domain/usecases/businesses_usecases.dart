import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/business_link.dart';
import '../entities/invitation.dart';
import '../repositories/businesses_repository.dart';

class GetMyBusinessesUseCase implements UseCase<List<BusinessLink>, NoParams> {
  final BusinessesRepository repository;

  GetMyBusinessesUseCase(this.repository);

  @override
  Future<Either<Failure, List<BusinessLink>>> call(NoParams params) => repository.myBusinesses();
}

/// People paste tokens from e-mails, with spaces and line breaks around them,
/// or the whole invitation link: both reduce to the token.
String normaliseInvitationToken(String input) {
  var text = input.trim();
  final marker = text.lastIndexOf('/invite/');
  if (marker >= 0) text = text.substring(marker + '/invite/'.length);
  final query = text.indexOf(RegExp(r'[?#]'));
  if (query >= 0) text = text.substring(0, query);
  return text.replaceAll(RegExp(r'\s+'), '');
}

class GetInvitationUseCase implements UseCase<Invitation, String> {
  final BusinessesRepository repository;

  GetInvitationUseCase(this.repository);

  @override
  Future<Either<Failure, Invitation>> call(String token) async {
    final clean = normaliseInvitationToken(token);
    if (clean.isEmpty) return const Left(ApiFailure('', code: 'invalid_token'));
    return repository.invitation(clean);
  }
}

class AcceptInvitationUseCase implements UseCase<BusinessLink, String> {
  final BusinessesRepository repository;

  AcceptInvitationUseCase(this.repository);

  @override
  Future<Either<Failure, BusinessLink>> call(String token) =>
      repository.acceptInvitation(normaliseInvitationToken(token));
}
