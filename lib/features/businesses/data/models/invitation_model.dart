import '../../../../core/config/platform_config.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/invitation.dart';

/// `{ business: { name, logo_url, primary_color }, email, name, expired,
/// accepted }`.
class InvitationModel extends Invitation {
  const InvitationModel({
    required super.token,
    required super.businessName,
    super.logoUrl,
    super.primaryColor,
    super.email,
    super.name,
    required super.expired,
    required super.accepted,
  });

  factory InvitationModel.fromJson(dynamic raw, String token) {
    final json = asMap(raw, 'invitation');
    final business = asMapOrNull(json['business']) ?? const {};
    final logo = readStringOrNull(business, 'logo_url');
    return InvitationModel(
      token: token,
      businessName: readString(business, 'name'),
      logoUrl: logo == null ? null : PlatformConfig.rewriteLoopback(logo),
      primaryColor: readStringOrNull(business, 'primary_color'),
      email: readStringOrNull(json, 'email'),
      name: readStringOrNull(json, 'name'),
      expired: readBool(json, 'expired'),
      accepted: readBool(json, 'accepted'),
    );
  }
}
