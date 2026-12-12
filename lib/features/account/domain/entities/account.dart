import 'package:equatable/equatable.dart';

/// A person's platform account (root docs/29 §4.2 `GET /v1/me`).
///
/// One account reaches every business the person deals with; the business
/// relationship itself lives in each CRM.
class Account extends Equatable {
  /// `acc_` + 24 base62 characters, minted by the platform.
  final String id;
  final String name;
  final String email;

  /// An inquiry needs a verified e-mail; signing in does not.
  final bool emailVerified;

  /// en, pt, es or fr. The app follows it.
  final String locale;

  const Account({
    required this.id,
    required this.name,
    required this.email,
    required this.emailVerified,
    required this.locale,
  });

  Account copyWith({String? name, bool? emailVerified, String? locale}) => Account(
        id: id,
        name: name ?? this.name,
        email: email,
        emailVerified: emailVerified ?? this.emailVerified,
        locale: locale ?? this.locale,
      );

  @override
  List<Object?> get props => [id, name, email, emailVerified, locale];
}
