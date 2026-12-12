import '../../../../core/config/platform_config.dart';
import '../../../../core/utils/json_read.dart';
import '../../../directory/data/models/business_model.dart';
import '../../domain/entities/business_link.dart';

/// `{ tenant, level, business: {…directory fields}, portal: { api_base_url,
/// tenant } | null }` — one row of `GET /v1/businesses`, and the `link` an
/// inquiry or an accepted invitation answers with.
class BusinessLinkModel extends BusinessLink {
  const BusinessLinkModel({
    required super.tenant,
    required super.level,
    required super.business,
    super.portal,
  });

  factory BusinessLinkModel.fromJson(dynamic raw) {
    var json = asMap(raw, 'link');
    // `{ link: {...} }` is what inquiries and invitations answer; unwrap it.
    if (json['link'] is Map && !json.containsKey('level')) json = asMap(json['link']);

    final tenant = readString(json, 'tenant');
    final business = asMapOrNull(json['business']);
    final portal = asMapOrNull(json['portal']);
    final apiBase = portal == null ? null : readStringOrNull(portal, 'api_base_url');

    return BusinessLinkModel(
      tenant: tenant,
      level: LinkLevel.parse(readStringOrNull(json, 'level')),
      business: business == null
          ? BusinessModel(tenant: tenant, name: tenant)
          : BusinessModel.fromJson(business, fallbackTenant: tenant),
      portal: apiBase == null
          ? null
          : PortalAddress(
              apiBaseUrl: PlatformConfig.rewriteLoopback(apiBase),
              tenant: readStringOrNull(portal!, 'tenant') ?? tenant,
            ),
    );
  }
}
