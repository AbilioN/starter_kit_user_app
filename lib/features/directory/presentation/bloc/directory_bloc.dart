import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/business.dart';
import '../../domain/usecases/directory_usecases.dart';

sealed class DirectoryEvent extends Equatable {
  const DirectoryEvent();

  @override
  List<Object?> get props => [];
}

class DirectoryStarted extends DirectoryEvent {
  const DirectoryStarted();
}

class DirectoryQueryChanged extends DirectoryEvent {
  final String query;

  const DirectoryQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Null shows every kind.
class DirectoryKindChanged extends DirectoryEvent {
  final String? kind;

  const DirectoryKindChanged(this.kind);

  @override
  List<Object?> get props => [kind];
}

class DirectoryMoreRequested extends DirectoryEvent {
  const DirectoryMoreRequested();
}

class DirectoryState extends Equatable {
  final String query;
  final String? kind;
  final List<Business> items;
  final int page;
  final int total;
  final bool loading;
  final bool loadingMore;
  final Failure? failure;

  const DirectoryState({
    this.query = '',
    this.kind,
    this.items = const [],
    this.page = 0,
    this.total = 0,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
  });

  bool get hasMore => items.length < total;

  DirectoryState copyWith({
    String? query,
    String? Function()? kind,
    List<Business>? items,
    int? page,
    int? total,
    bool? loading,
    bool? loadingMore,
    Failure? Function()? failure,
  }) =>
      DirectoryState(
        query: query ?? this.query,
        kind: kind != null ? kind() : this.kind,
        items: items ?? this.items,
        page: page ?? this.page,
        total: total ?? this.total,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        failure: failure != null ? failure() : this.failure,
      );

  @override
  List<Object?> get props => [query, kind, items, page, total, loading, loadingMore, failure];
}

/// The directory: search, filter by kind, 20 at a time (root docs/29 §6.2).
class DirectoryBloc extends Bloc<DirectoryEvent, DirectoryState> {
  final SearchDirectoryUseCase search;

  /// Answers that arrive after a newer search began are dropped, so typing
  /// fast never shows the results of an older query.
  int _generation = 0;

  DirectoryBloc(this.search) : super(const DirectoryState()) {
    on<DirectoryStarted>((event, emit) => _reload(emit));
    on<DirectoryQueryChanged>((event, emit) {
      if (event.query.trim() == state.query) return Future.value();
      return _reload(emit, query: event.query.trim());
    });
    on<DirectoryKindChanged>((event, emit) => _reload(emit, kind: () => event.kind));
    on<DirectoryMoreRequested>(_onMore);
  }

  Future<void> _reload(Emitter<DirectoryState> emit, {String? query, String? Function()? kind}) async {
    final generation = ++_generation;
    final next = state.copyWith(query: query, kind: kind, loading: true, failure: () => null);
    emit(next);
    final result = await search(SearchDirectoryParams(query: next.query, kind: next.kind, page: 1));
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(next.copyWith(loading: false, failure: () => failure, items: const [], total: 0)),
      (page) => emit(next.copyWith(loading: false, items: page.items, page: page.page, total: page.total)),
    );
  }

  Future<void> _onMore(DirectoryMoreRequested event, Emitter<DirectoryState> emit) async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final generation = _generation;
    emit(state.copyWith(loadingMore: true));
    final result = await search(SearchDirectoryParams(query: state.query, kind: state.kind, page: state.page + 1));
    if (generation != _generation) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: () => failure)),
      (page) => emit(state.copyWith(
        loadingMore: false,
        items: [...state.items, ...page.items],
        page: page.page,
        total: page.total,
      )),
    );
  }
}
