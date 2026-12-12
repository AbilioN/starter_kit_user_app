import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/account_usecases.dart';

/// The platform session as the whole app sees it: unknown at startup, then
/// signed in as someone or signed out. The app root navigates on its changes,
/// so no screen has to know where to go after signing in or out.

sealed class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => [];
}

/// Restores a session kept on this device.
class SessionStarted extends SessionEvent {
  const SessionStarted();
}

/// A sign-in or a verification succeeded.
class SessionSignedIn extends SessionEvent {
  final Account account;

  const SessionSignedIn(this.account);

  @override
  List<Object?> get props => [account];
}

class SessionAccountRefreshRequested extends SessionEvent {
  const SessionAccountRefreshRequested();
}

class SessionLocaleChangeRequested extends SessionEvent {
  final String locale;

  const SessionLocaleChangeRequested(this.locale);

  @override
  List<Object?> get props => [locale];
}

class SessionSignOutRequested extends SessionEvent {
  const SessionSignOutRequested();
}

class _SessionExpired extends SessionEvent {
  const _SessionExpired();
}

enum SessionStatus { unknown, signedOut, signedIn }

class SessionState extends Equatable {
  final SessionStatus status;
  final Account? account;

  /// Set when the platform ended the session rather than the person.
  final bool expired;

  /// The last failure of a session-level action (changing the language).
  final Failure? failure;

  const SessionState({
    this.status = SessionStatus.unknown,
    this.account,
    this.expired = false,
    this.failure,
  });

  bool get isSignedIn => status == SessionStatus.signedIn;

  @override
  List<Object?> get props => [status, account, expired, failure];
}

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final RestoreSessionUseCase restoreSession;
  final GetAccountUseCase getAccount;
  final UpdateAccountUseCase updateAccount;
  final SignOutUseCase signOut;
  StreamSubscription<void>? _expirySubscription;

  SessionBloc({
    required this.restoreSession,
    required this.getAccount,
    required this.updateAccount,
    required this.signOut,
    required WatchSessionExpiryUseCase watchExpiry,
  }) : super(const SessionState()) {
    on<SessionStarted>(_onStarted);
    on<SessionSignedIn>((event, emit) => emit(SessionState(status: SessionStatus.signedIn, account: event.account)));
    on<SessionAccountRefreshRequested>(_onRefresh);
    on<SessionLocaleChangeRequested>(_onLocale);
    on<SessionSignOutRequested>(_onSignOut);
    on<_SessionExpired>((event, emit) {
      if (state.status == SessionStatus.signedIn) {
        emit(const SessionState(status: SessionStatus.signedOut, expired: true));
      }
    });
    _expirySubscription = watchExpiry().listen((_) => add(const _SessionExpired()));
  }

  Future<void> _onStarted(SessionStarted event, Emitter<SessionState> emit) async {
    final result = await restoreSession(const NoParams());
    result.fold(
      // Offline at startup: the session is kept on the device but cannot be
      // confirmed. Treated as signed out for now; the tokens stay stored, so
      // the next launch with a network restores it.
      (failure) => emit(SessionState(status: SessionStatus.signedOut, failure: failure)),
      (account) => emit(account == null
          ? const SessionState(status: SessionStatus.signedOut)
          : SessionState(status: SessionStatus.signedIn, account: account)),
    );
  }

  Future<void> _onRefresh(SessionAccountRefreshRequested event, Emitter<SessionState> emit) async {
    if (!state.isSignedIn) return;
    final result = await getAccount(const NoParams());
    result.fold(
      (failure) => null,
      (account) => emit(SessionState(status: SessionStatus.signedIn, account: account)),
    );
  }

  Future<void> _onLocale(SessionLocaleChangeRequested event, Emitter<SessionState> emit) async {
    if (!state.isSignedIn) return;
    final result = await updateAccount(UpdateAccountParams(locale: event.locale));
    result.fold(
      (failure) => emit(SessionState(status: state.status, account: state.account, failure: failure)),
      (account) => emit(SessionState(status: SessionStatus.signedIn, account: account)),
    );
  }

  Future<void> _onSignOut(SessionSignOutRequested event, Emitter<SessionState> emit) async {
    await signOut(const NoParams());
    emit(const SessionState(status: SessionStatus.signedOut));
  }

  @override
  Future<void> close() async {
    await _expirySubscription?.cancel();
    return super.close();
  }
}
