import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/account.dart';
import '../repositories/account_repository.dart';

class SignInParams extends Equatable {
  final String email;
  final String password;

  const SignInParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignInUseCase implements UseCase<Account, SignInParams> {
  final AccountRepository repository;

  SignInUseCase(this.repository);

  @override
  Future<Either<Failure, Account>> call(SignInParams params) =>
      repository.signIn(params.email.trim(), params.password);
}

class CreateAccountParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final String locale;

  const CreateAccountParams({
    required this.name,
    required this.email,
    required this.password,
    required this.locale,
  });

  @override
  List<Object?> get props => [name, email, password, locale];
}

class CreateAccountUseCase implements UseCase<Account, CreateAccountParams> {
  final AccountRepository repository;

  CreateAccountUseCase(this.repository);

  @override
  Future<Either<Failure, Account>> call(CreateAccountParams params) => repository.register(
        name: params.name.trim(),
        email: params.email.trim(),
        password: params.password,
        locale: params.locale,
      );
}

class VerifyEmailCodeParams extends Equatable {
  final String email;
  final String code;

  const VerifyEmailCodeParams({required this.email, required this.code});

  @override
  List<Object?> get props => [email, code];
}

class VerifyEmailCodeUseCase implements UseCase<Account, VerifyEmailCodeParams> {
  final AccountRepository repository;

  VerifyEmailCodeUseCase(this.repository);

  @override
  Future<Either<Failure, Account>> call(VerifyEmailCodeParams params) =>
      repository.verifyEmail(params.email.trim(), params.code.trim());
}

class ResendCodeUseCase implements UseCase<Unit, String> {
  final AccountRepository repository;

  ResendCodeUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String email) => repository.resendCode(email.trim());
}

class RequestPasswordResetUseCase implements UseCase<Unit, String> {
  final AccountRepository repository;

  RequestPasswordResetUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String email) => repository.forgotPassword(email.trim());
}

class ResetPasswordParams extends Equatable {
  final String email;
  final String code;
  final String password;

  const ResetPasswordParams({required this.email, required this.code, required this.password});

  @override
  List<Object?> get props => [email, code, password];
}

class ResetPasswordUseCase implements UseCase<Unit, ResetPasswordParams> {
  final AccountRepository repository;

  ResetPasswordUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ResetPasswordParams params) => repository.resetPassword(
        email: params.email.trim(),
        code: params.code.trim(),
        password: params.password,
      );
}

class RestoreSessionUseCase implements UseCase<Account?, NoParams> {
  final AccountRepository repository;

  RestoreSessionUseCase(this.repository);

  @override
  Future<Either<Failure, Account?>> call(NoParams params) => repository.restoreSession();
}

class GetAccountUseCase implements UseCase<Account, NoParams> {
  final AccountRepository repository;

  GetAccountUseCase(this.repository);

  @override
  Future<Either<Failure, Account>> call(NoParams params) => repository.getAccount();
}

class UpdateAccountParams extends Equatable {
  final String? name;
  final String? locale;

  const UpdateAccountParams({this.name, this.locale});

  @override
  List<Object?> get props => [name, locale];
}

class UpdateAccountUseCase implements UseCase<Account, UpdateAccountParams> {
  final AccountRepository repository;

  UpdateAccountUseCase(this.repository);

  @override
  Future<Either<Failure, Account>> call(UpdateAccountParams params) =>
      repository.updateAccount(name: params.name, locale: params.locale);
}

class SignOutUseCase implements UseCase<Unit, NoParams> {
  final AccountRepository repository;

  SignOutUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => repository.signOut();
}

/// Not a request: the stream the session bloc listens to, so a session the
/// platform ended sends the person back to the sign-in screen.
class WatchSessionExpiryUseCase {
  final AccountRepository repository;

  WatchSessionExpiryUseCase(this.repository);

  Stream<void> call() => repository.sessionExpired;
}
