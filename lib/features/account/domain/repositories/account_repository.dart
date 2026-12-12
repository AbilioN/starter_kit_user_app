import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/account.dart';

/// The person's platform account and session (root docs/29 §4.2).
///
/// Tokens never appear here: they are a data-layer concern, stored and
/// refreshed behind this interface. The domain only knows whether someone is
/// signed in, and as whom.
abstract class AccountRepository {
  /// `POST /v1/auth/login`. Unverified accounts may sign in.
  Future<Either<Failure, Account>> signIn(String email, String password);

  /// `POST /v1/auth/register`: creates the account and sends a 6-digit code.
  /// Does not sign in; verifying the code does.
  Future<Either<Failure, Account>> register({
    required String name,
    required String email,
    required String password,
    required String locale,
  });

  /// `POST /v1/auth/verify`: verifies the e-mail and signs in.
  Future<Either<Failure, Account>> verifyEmail(String email, String code);

  /// `POST /v1/auth/resend`: always succeeds (no account enumeration).
  Future<Either<Failure, Unit>> resendCode(String email);

  /// `POST /v1/auth/forgot`: sends a reset code.
  Future<Either<Failure, Unit>> forgotPassword(String email);

  /// `POST /v1/auth/reset`: sets a new password and ends every session.
  Future<Either<Failure, Unit>> resetPassword({
    required String email,
    required String code,
    required String password,
  });

  /// The account of a session kept on this device, or null when there is none.
  Future<Either<Failure, Account?>> restoreSession();

  /// `GET /v1/me`.
  Future<Either<Failure, Account>> getAccount();

  /// `PATCH /v1/me`.
  Future<Either<Failure, Account>> updateAccount({String? name, String? locale});

  /// `POST /v1/auth/logout`, then forgets the session locally whatever the
  /// server said.
  Future<Either<Failure, Unit>> signOut();

  /// Fires when the session ends without the person asking: a refresh the
  /// platform refused, or a request still unauthorised after refreshing.
  Stream<void> get sessionExpired;
}
