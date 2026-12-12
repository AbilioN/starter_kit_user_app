import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/business_link.dart';
import '../../domain/usecases/businesses_usecases.dart';

class MyBusinessesState extends Equatable {
  final List<BusinessLink> links;
  final bool loading;
  final Failure? failure;

  const MyBusinessesState({this.links = const [], this.loading = false, this.failure});

  @override
  List<Object?> get props => [links, loading, failure];
}

class MyBusinessesCubit extends Cubit<MyBusinessesState> {
  final GetMyBusinessesUseCase getMyBusinesses;

  MyBusinessesCubit(this.getMyBusinesses) : super(const MyBusinessesState());

  Future<void> load() async {
    emit(MyBusinessesState(links: state.links, loading: true));
    final result = await getMyBusinesses(const NoParams());
    result.fold(
      (failure) => emit(MyBusinessesState(links: state.links, failure: failure)),
      (links) => emit(MyBusinessesState(links: links)),
    );
  }
}
