import 'dart:async';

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

/// Inside a business: `GET /me`, `/home`, and what its sections need (root
/// docs/29 §6.4, docs/32 §5.1).
class BusinessHomeCubit extends Cubit<BusinessHomeState> {
  final GetPortalHomeUseCase getHome;
  final String tenant;
  StreamSubscription<String>? _upgrades;

  /// [upgrades]: the tenants whose person just became a client. This
  /// business's home is read again at once, so a prospect who accepted a
  /// proposal finds their events without leaving.
  BusinessHomeCubit({required this.getHome, required this.tenant, Stream<String>? upgrades})
      : super(const BusinessHomeState()) {
    _upgrades = upgrades?.where((t) => t == tenant).listen((_) => load());
  }

  Future<void> load() async {
    if (isClosed) return;
    emit(BusinessHomeState(home: state.home, loading: true));
    final result = await getHome(tenant);
    if (isClosed) return;
    result.fold(
      (failure) => emit(BusinessHomeState(home: state.home, failure: failure)),
      (home) => emit(BusinessHomeState(home: home)),
    );
  }

  @override
  Future<void> close() async {
    await _upgrades?.cancel();
    return super.close();
  }
}
