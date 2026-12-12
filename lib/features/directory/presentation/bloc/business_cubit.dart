import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../businesses/domain/entities/business_link.dart';
import '../../domain/entities/business.dart';
import '../../domain/usecases/directory_usecases.dart';

class BusinessState extends Equatable {
  final Business? business;
  final bool loading;
  final Failure? loadFailure;
  final bool sending;
  final Failure? sendFailure;

  /// Set once the inquiry went through: the person is now `interested`.
  final BusinessLink? sentLink;

  const BusinessState({
    this.business,
    this.loading = false,
    this.loadFailure,
    this.sending = false,
    this.sendFailure,
    this.sentLink,
  });

  @override
  List<Object?> get props => [business, loading, loadFailure, sending, sendFailure, sentLink];
}

/// A business's directory page and its "Send a message" form.
class BusinessCubit extends Cubit<BusinessState> {
  final GetBusinessUseCase getBusiness;
  final SendInquiryUseCase sendInquiry;

  BusinessCubit({required this.getBusiness, required this.sendInquiry}) : super(const BusinessState());

  /// Shows [known] at once (from the list) and refreshes it from the server.
  Future<void> load(String tenant, {Business? known}) async {
    emit(BusinessState(business: known, loading: true));
    final result = await getBusiness(tenant);
    result.fold(
      (failure) => emit(BusinessState(business: known, loadFailure: known == null ? failure : null)),
      (business) => emit(BusinessState(business: business)),
    );
  }

  Future<void> send(String message, {String? phone}) async {
    final business = state.business;
    if (business == null || state.sending) return;
    emit(BusinessState(business: business, sending: true));
    final result = await sendInquiry(SendInquiryParams(tenant: business.tenant, message: message, phone: phone));
    result.fold(
      (failure) => emit(BusinessState(business: business, sendFailure: failure)),
      (link) => emit(BusinessState(business: business, sentLink: link)),
    );
  }
}
