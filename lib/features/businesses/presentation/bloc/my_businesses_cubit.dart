import 'dart:async';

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

  /// How often, and how many times, the list is read while it waits for a
  /// link to become `client` (the platform learns it by webhook).
  final Duration pollEvery;
  final int pollTimes;
  StreamSubscription<String>? _upgrades;
  final Set<String> _following = {};

  MyBusinessesCubit(
    this.getMyBusinesses, {
    Stream<String>? upgrades,
    this.pollEvery = const Duration(seconds: 2),
    this.pollTimes = 10,
  }) : super(const MyBusinessesState()) {
    _upgrades = upgrades?.listen(follow);
  }

  Future<void> load() async {
    if (isClosed) return;
    emit(MyBusinessesState(links: state.links, loading: true));
    final result = await getMyBusinesses(const NoParams());
    if (isClosed) return;
    result.fold(
      (failure) => emit(MyBusinessesState(links: state.links, failure: failure)),
      (links) => emit(MyBusinessesState(links: links)),
    );
  }

  /// The person just became a client of [tenant]: the list is read until
  /// its link says so, briefly (root docs/32 §8).
  Future<void> follow(String tenant) async {
    if (!_following.add(tenant)) return;
    try {
      for (var i = 0; i < pollTimes && !isClosed; i++) {
        await load();
        if (state.links.any((l) => l.tenant == tenant && l.level == LinkLevel.client)) return;
        await Future<void>.delayed(pollEvery);
      }
    } finally {
      _following.remove(tenant);
    }
  }

  @override
  Future<void> close() async {
    await _upgrades?.cancel();
    return super.close();
  }
}
