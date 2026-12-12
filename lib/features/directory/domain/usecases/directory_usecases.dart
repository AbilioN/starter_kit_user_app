import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../businesses/domain/entities/business_link.dart';
import '../entities/business.dart';
import '../repositories/directory_repository.dart';

class SearchDirectoryParams extends Equatable {
  final String? query;
  final String? kind;
  final int page;

  const SearchDirectoryParams({this.query, this.kind, this.page = 1});

  @override
  List<Object?> get props => [query, kind, page];
}

class SearchDirectoryUseCase implements UseCase<DirectoryPage, SearchDirectoryParams> {
  final DirectoryRepository repository;

  SearchDirectoryUseCase(this.repository);

  @override
  Future<Either<Failure, DirectoryPage>> call(SearchDirectoryParams params) {
    final q = params.query?.trim();
    return repository.search(
      query: (q == null || q.isEmpty) ? null : q,
      kind: params.kind,
      page: params.page,
    );
  }
}

class GetBusinessUseCase implements UseCase<Business, String> {
  final DirectoryRepository repository;

  GetBusinessUseCase(this.repository);

  @override
  Future<Either<Failure, Business>> call(String tenant) => repository.business(tenant);
}

class SendInquiryParams extends Equatable {
  final String tenant;
  final String message;
  final String? phone;

  const SendInquiryParams({required this.tenant, required this.message, this.phone});

  @override
  List<Object?> get props => [tenant, message, phone];
}

class SendInquiryUseCase implements UseCase<BusinessLink, SendInquiryParams> {
  final DirectoryRepository repository;

  SendInquiryUseCase(this.repository);

  /// The message is 1–2000 characters (docs/29 §4.2); checked here too so a
  /// form never sends what the platform would refuse.
  @override
  Future<Either<Failure, BusinessLink>> call(SendInquiryParams params) async {
    final message = params.message.trim();
    if (message.isEmpty || message.length > 2000) {
      return const Left(ApiFailure('', code: 'invalid_message'));
    }
    final phone = params.phone?.trim();
    return repository.sendInquiry(
      params.tenant,
      message: message,
      phone: (phone == null || phone.isEmpty) ? null : phone,
    );
  }
}
