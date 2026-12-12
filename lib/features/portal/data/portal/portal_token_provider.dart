import '../../../../core/config/platform_config.dart';
import '../../../../core/network/platform_client.dart';
import '../../../../core/utils/json_read.dart';

/// A portal token and where to use it (root docs/29 §4.2
/// `POST /v1/businesses/{tenant}/portal-token`).
class PortalAccess {
  final String token;
  final DateTime expiresAt;

  /// `<crm_base_url>/api/portal/v1`, without a trailing slash.
  final String apiBaseUrl;

  /// The subdomain the CRM resolves; what `?tenant=` carries locally.
  final String tenant;

  const PortalAccess({
    required this.token,
    required this.expiresAt,
    required this.apiBaseUrl,
    required this.tenant,
  });

  factory PortalAccess.fromJson(dynamic raw, String requestedTenant, DateTime now) {
    final json = asMap(raw, 'portal token');
    final token = readStringOrNull(json, 'token');
    final base = readStringOrNull(json, 'api_base_url');
    if (token == null || base == null) {
      throw const FormatException('The portal-token answer has no token or address');
    }
    final trimmed = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return PortalAccess(
      token: token,
      expiresAt: now.add(Duration(seconds: readInt(json, 'expires_in', 900))),
      apiBaseUrl: PlatformConfig.rewriteLoopback(trimmed),
      tenant: readStringOrNull(json, 'tenant') ?? requestedTenant,
    );
  }
}

/// Mints portal tokens and keeps each until it is about to expire.
///
/// A portal token is reusable for its 15 minutes (only server tokens are
/// single-use), so every call to one business shares it. Minting is
/// single-flight per business: the home screen's three parallel calls ask
/// the platform once.
class PortalTokenProvider {
  final Future<PortalAccess> Function(String tenant) _mint;
  final DateTime Function() _now;

  static const Duration expiryMargin = Duration(seconds: 30);

  final Map<String, PortalAccess> _cache = {};
  final Map<String, Future<PortalAccess>> _minting = {};

  PortalTokenProvider(this._mint, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Mints through the platform API: the session's access token goes with
  /// the call, and a 401 there refreshes the session first.
  factory PortalTokenProvider.platform(PlatformApiClient client, {DateTime Function()? now}) {
    final clock = now ?? DateTime.now;
    return PortalTokenProvider(
      (tenant) async {
        final body = await client.post('/v1/businesses/${Uri.encodeComponent(tenant)}/portal-token');
        return PortalAccess.fromJson(body, tenant, clock());
      },
      now: clock,
    );
  }

  Future<PortalAccess> get(String tenant) {
    final cached = _cache[tenant];
    if (cached != null && cached.expiresAt.subtract(expiryMargin).isAfter(_now())) {
      return Future.value(cached);
    }
    final running = _minting[tenant];
    if (running != null) return running;

    final future = _mint(tenant).then((access) {
      _cache[tenant] = access;
      return access;
    });
    _minting[tenant] = future;
    return future.whenComplete(() => _minting.remove(tenant));
  }

  /// Drops [tenant]'s token, if it is still [token] (another call may have
  /// minted a new one meanwhile).
  void invalidate(String tenant, [String? token]) {
    if (token == null || _cache[tenant]?.token == token) _cache.remove(tenant);
  }

  void clear() => _cache.clear();
}
