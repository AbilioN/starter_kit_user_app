import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/business_link.dart';
import '../entities/invitation.dart';

/// The person's businesses and the invitations that link them (root docs/29
/// §4.2).
abstract class BusinessesRepository {
  /// `GET /v1/businesses`.
  Future<Either<Failure, List<BusinessLink>>> myBusinesses();

  /// `GET /v1/invitations/{token}`: public, so it can be shown before
  /// signing in.
  Future<Either<Failure, Invitation>> invitation(String token);

  /// `POST /v1/invitations/{token}/accept`: needs a session. 410
  /// `invitation_expired`, 409 `invitation_used`.
  Future<Either<Failure, BusinessLink>> acceptInvitation(String token);
}
