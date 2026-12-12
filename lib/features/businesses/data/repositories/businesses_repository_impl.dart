import 'package:dartz/dartz.dart';

import '../../../../core/error/api_guard.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/business_link.dart';
import '../../domain/entities/invitation.dart';
import '../../domain/repositories/businesses_repository.dart';
import '../datasources/businesses_remote_data_source.dart';

class BusinessesRepositoryImpl implements BusinessesRepository {
  final BusinessesRemoteDataSource _remote;

  BusinessesRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<BusinessLink>>> myBusinesses() => guardApi(() => _remote.myBusinesses());

  @override
  Future<Either<Failure, Invitation>> invitation(String token) => guardApi(() => _remote.invitation(token));

  @override
  Future<Either<Failure, BusinessLink>> acceptInvitation(String token) => guardApi(() => _remote.accept(token));
}
