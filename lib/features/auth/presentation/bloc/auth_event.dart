part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class LoginRequested extends AuthEvent {
  /// The workspace the person typed. Carried on the event rather than read
  /// from storage by the bloc, because it has to be *established* before the
  /// login call goes out — the backend answers `Tenant not found.` before it
  /// ever looks at credentials.
  final String tenant;
  final String email;
  final String password;

  const LoginRequested({
    required this.tenant,
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => [tenant, email, password];
}

class RegisterRequested extends AuthEvent {
  /// Registration creates the account inside one workspace, so it needs the
  /// same precondition as login.
  final String tenant;
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;

  const RegisterRequested({
    required this.tenant,
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object> get props => [tenant, name, email, password, passwordConfirmation];
}

class VerifyEmailRequested extends AuthEvent {
  final String email;
  final String code;

  const VerifyEmailRequested({
    required this.email,
    required this.code,
  });

  @override
  List<Object> get props => [email, code];
}

class LogoutRequested extends AuthEvent {}

class ForgotPasswordRequested extends AuthEvent {
  final String email;

  const ForgotPasswordRequested({required this.email});

  @override
  List<Object> get props => [email];
}

class UpdateProfileRequested extends AuthEvent {
  final String name;

  const UpdateProfileRequested({required this.name});

  @override
  List<Object> get props => [name];
}

class ChangePasswordRequested extends AuthEvent {
  final String currentPassword;
  final String newPassword;
  final String confirmation;

  const ChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmation,
  });

  @override
  List<Object> get props => [currentPassword, newPassword, confirmation];
}

class LoadProfileRequested extends AuthEvent {} 