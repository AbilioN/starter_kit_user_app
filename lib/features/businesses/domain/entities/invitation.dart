import 'package:equatable/equatable.dart';

/// An invitation a business sent by e-mail (root docs/29 §4.2
/// `GET /v1/invitations/{token}`). The mobile app takes the token pasted.
class Invitation extends Equatable {
  final String token;
  final String businessName;
  final String? logoUrl;
  final String? primaryColor;

  /// Who it was sent to; used to pre-fill the account form.
  final String? email;
  final String? name;
  final bool expired;
  final bool accepted;

  const Invitation({
    required this.token,
    required this.businessName,
    this.logoUrl,
    this.primaryColor,
    this.email,
    this.name,
    required this.expired,
    required this.accepted,
  });

  bool get canAccept => !expired && !accepted;

  @override
  List<Object?> get props => [token, businessName, logoUrl, primaryColor, email, name, expired, accepted];
}
