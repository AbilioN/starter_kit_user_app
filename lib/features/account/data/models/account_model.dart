import '../../../../core/utils/json_read.dart';
import '../../domain/entities/account.dart';

/// `{ id, name, email, email_verified, locale }` (root docs/29 §4.2).
class AccountModel extends Account {
  const AccountModel({
    required super.id,
    required super.name,
    required super.email,
    required super.emailVerified,
    required super.locale,
  });

  static const supportedLocales = ['en', 'pt', 'es', 'fr'];

  factory AccountModel.fromJson(dynamic raw) {
    var json = asMap(raw, 'account');
    // Register, verify, login and refresh answer `{ account: {...}, ... }`.
    if (json['account'] is Map && !json.containsKey('email')) json = asMap(json['account'], 'account');
    final locale = readString(json, 'locale', 'en');
    return AccountModel(
      id: readString(json, 'id'),
      name: readString(json, 'name'),
      email: readString(json, 'email'),
      // `email_verified` is the contract; `email_verified_at` is accepted too
      // in case the column leaks through as it is stored.
      emailVerified: json.containsKey('email_verified')
          ? readBool(json, 'email_verified')
          : readStringOrNull(json, 'email_verified_at') != null,
      locale: supportedLocales.contains(locale) ? locale : 'en',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'email_verified': emailVerified,
        'locale': locale,
      };
}
