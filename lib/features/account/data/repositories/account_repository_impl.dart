import 'package:dartz/dartz.dart';

import '../../../../core/error/api_guard.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/session/session_manager.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountRemoteDataSource _remote;
  final SessionManager _session;

  /// Called when the session ends, by the person or by the platform: cached
  /// portal tokens belong to the session and must go with it.
  final void Function()? onSignedOut;

  AccountRepositoryImpl(this._remote, this._session, {this.onSignedOut}) {
    _session.expired.listen((_) => onSignedOut?.call());
  }

  @override
  Future<Either<Failure, Account>> signIn(String email, String password) =>
      guardApi(() => _remote.signIn(email, password));

  @override
  Future<Either<Failure, Account>> register({
    required String name,
    required String email,
    required String password,
    required String locale,
  }) =>
      guardApi(() => _remote.register(name: name, email: email, password: password, locale: locale));

  @override
  Future<Either<Failure, Account>> verifyEmail(String email, String code) =>
      guardApi(() => _remote.verify(email, code));

  @override
  Future<Either<Failure, Unit>> resendCode(String email) => guardApi(() async {
        await _remote.resend(email);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> forgotPassword(String email) => guardApi(() async {
        await _remote.forgot(email);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> resetPassword({
    required String email,
    required String code,
    required String password,
  }) =>
      guardApi(() async {
        await _remote.reset(email, code, password);
        return unit;
      });

  @override
  Future<Either<Failure, Account?>> restoreSession() async {
    if (!await _session.hasSession) return const Right(null);
    final result = await guardApi(() => _remote.me());
    return result.fold(
      (failure) async {
        // The platform refused the session: it is already forgotten by the
        // client. Anything else (offline) keeps it, and is reported.
        if (!await _session.hasSession) return const Right(null);
        return Left(failure);
      },
      (account) => Right(account),
    );
  }

  @override
  Future<Either<Failure, Account>> getAccount() => guardApi(() => _remote.me());

  @override
  Future<Either<Failure, Account>> updateAccount({String? name, String? locale}) =>
      guardApi(() => _remote.updateMe(name: name, locale: locale));

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Signing out must work offline too: the local session goes regardless.
    }
    await _session.clear();
    onSignedOut?.call();
    return const Right(unit);
  }

  @override
  Stream<void> get sessionExpired => _session.expired;
}
