import 'package:equatable/equatable.dart';

import '../../../directory/domain/entities/business.dart';

/// Where a person stands with a business (root docs/29 §4.1 `links.level`).
enum LinkLevel {
  /// An inquiry was sent or an invitation accepted: "Request sent".
  interested,

  /// A deal reached a stage that grants the portal: the business opens.
  client,

  /// The business ended portal access.
  ended,

  /// A level this version of the app does not know.
  unknown;

  static LinkLevel parse(String? value) => switch (value) {
        'interested' => LinkLevel.interested,
        'client' => LinkLevel.client,
        'ended' => LinkLevel.ended,
        _ => LinkLevel.unknown,
      };
}

/// Where the business's portal API lives: given at `client`, and at
/// `interested` once the business can show the person proposals (root
/// docs/32 §5.1); never at `ended`.
class PortalAddress extends Equatable {
  final String apiBaseUrl;
  final String tenant;

  const PortalAddress({required this.apiBaseUrl, required this.tenant});

  @override
  List<Object?> get props => [apiBaseUrl, tenant];
}

/// One of the person's businesses (`GET /v1/businesses`).
class BusinessLink extends Equatable {
  final String tenant;
  final LinkLevel level;
  final Business business;
  final PortalAddress? portal;

  const BusinessLink({
    required this.tenant,
    required this.level,
    required this.business,
    this.portal,
  });

  /// A client's business opens; so does an interested one the platform
  /// gives a portal to, in prospect mode (its proposals only).
  bool get opens => level == LinkLevel.client || (level == LinkLevel.interested && portal != null);

  @override
  List<Object?> get props => [tenant, level, business, portal];
}
