import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/account_usecases.dart';

/// One submission of an account form: sign in, create an account, verify,
/// resend, forgot, reset. Each page owns one; the session itself lives in
/// the SessionBloc.
enum AuthFormStatus { idle, submitting, success, failure }

enum AuthAction { signIn, register, verify, resend, forgot, reset }

class AuthFormState extends Equatable {
  final AuthFormStatus status;
  final AuthAction? action;
  final Failure? failure;

  /// The account a sign-in, a registration or a verification answered with.
  final Account? account;

  const AuthFormState({this.status = AuthFormStatus.idle, this.action, this.failure, this.account});

  bool get submitting => status == AuthFormStatus.submitting;

  @override
  List<Object?> get props => [status, action, failure, account];
}

class AuthFormCubit extends Cubit<AuthFormState> {
  final SignInUseCase signInUseCase;
  final CreateAccountUseCase createAccountUseCase;
  final VerifyEmailCodeUseCase verifyUseCase;
  final ResendCodeUseCase resendUseCase;
  final RequestPasswordResetUseCase forgotUseCase;
  final ResetPasswordUseCase resetUseCase;

  AuthFormCubit({
    required this.signInUseCase,
    required this.createAccountUseCase,
    required this.verifyUseCase,
    required this.resendUseCase,
    required this.forgotUseCase,
    required this.resetUseCase,
  }) : super(const AuthFormState());

  Future<void> signIn(String email, String password) => _run(
        AuthAction.signIn,
        () => signInUseCase(SignInParams(email: email, password: password)),
      );

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String locale,
  }) =>
      _run(
        AuthAction.register,
        () => createAccountUseCase(CreateAccountParams(name: name, email: email, password: password, locale: locale)),
      );

  Future<void> verify(String email, String code) =>
      _run(AuthAction.verify, () => verifyUseCase(VerifyEmailCodeParams(email: email, code: code)));

  Future<void> resend(String email) => _run(AuthAction.resend, () => resendUseCase(email));

  Future<void> forgot(String email) => _run(AuthAction.forgot, () => forgotUseCase(email));

  Future<void> reset({required String email, required String code, required String password}) => _run(
        AuthAction.reset,
        () => resetUseCase(ResetPasswordParams(email: email, code: code, password: password)),
      );

  Future<void> _run(AuthAction action, Future<Either<Failure, Object?>> Function() call) async {
    if (state.submitting) return;
    emit(AuthFormState(status: AuthFormStatus.submitting, action: action));
    final result = await call();
    result.fold(
      (failure) => emit(AuthFormState(status: AuthFormStatus.failure, action: action, failure: failure)),
      (value) => emit(AuthFormState(
        status: AuthFormStatus.success,
        action: action,
        account: value is Account ? value : null,
      )),
    );
  }
}
