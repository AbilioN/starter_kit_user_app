import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/portal_usecases.dart';

class BusinessHomeState extends Equatable {
  final PortalHome? home;
  final bool loading;
  final Failure? failure;

  const BusinessHomeState({this.home, this.loading = false, this.failure});

  @override
  List<Object?> get props => [home, loading, failure];
}

/// Inside a business: `GET /me`, `/home` and `/events` (root docs/29 §6.4).
class BusinessHomeCubit extends Cubit<BusinessHomeState> {
  final GetPortalHomeUseCase getHome;
  final String tenant;

  BusinessHomeCubit({required this.getHome, required this.tenant}) : super(const BusinessHomeState());

  Future<void> load() async {
    emit(BusinessHomeState(home: state.home, loading: true));
    final result = await getHome(tenant);
    result.fold(
      (failure) => emit(BusinessHomeState(home: state.home, failure: failure)),
      (home) => emit(BusinessHomeState(home: home)),
    );
  }
}
