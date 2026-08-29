import 'package:flutter/foundation.dart';

/// Where the API lives, and how this request says which workspace it is for.
///
/// The backend resolves the tenant from the request's **subdomain**. It also
/// accepts `?tenant=`, but only when running in `local` or `testing` — that is
/// a deliberate restriction on its side (see IdentifyTenant): a query parameter
/// that could select any workspace would undo the isolation database-per-tenant
/// exists to provide.
///
/// So the two environments genuinely differ, and this class is where that
/// difference lives:
///
///  * **debug / local** — one host, tenant in the query string. Subdomains are
///    not an option here: the Android emulator reaches the developer machine at
///    the fixed alias 10.0.2.2, and there is no DNS in front of it to give
///    `tenant-a.` a meaning.
///  * **release** — the tenant *is* the host. Nothing tenant-related travels in
///    the query string, because the server would ignore it anyway.
class ApiConfig {
  /// 10.0.2.2 is the Android emulator's alias for the host machine's loopback.
  /// An iOS simulator shares the host's own loopback, so it uses localhost.
  static const String _devAndroidHost = 'http://10.0.2.2:8006';
  static const String _devAppleHost = 'http://localhost:8006';

  /// The domain tenants are subdomains of, in production.
  ///
  /// TODO: point this at the real domain before the first release build. It is
  /// deliberately not a placeholder that "works": a wrong host here fails at
  /// once and visibly, which is far better than silently reaching the wrong
  /// environment.
  static const String _productionDomain = 'example.com';

  /// In release the tenant travels as the subdomain; in debug, as `?tenant=`.
  static bool get useSubdomainRouting => kReleaseMode;

  static bool get tenantTravelsInQuery => !useSubdomainRouting;

  /// The base URL for a given workspace.
  ///
  /// [tenant] is only consulted in subdomain mode. In query mode the caller
  /// (HttpService's interceptor) appends it per request instead, so a change of
  /// workspace does not require rebuilding the client.
  static String baseUrlFor(String? tenant) {
    if (useSubdomainRouting) {
      final slug = (tenant == null || tenant.isEmpty) ? 'app' : tenant;
      return 'https://$slug.$_productionDomain/api';
    }

    final host = defaultTargetPlatform == TargetPlatform.iOS
        ? _devAppleHost
        : _devAndroidHost;

    return '$host/api';
  }

  /// The URL the client is built with at startup, before anyone has said which
  /// workspace they belong to. In query mode it is already correct; in
  /// subdomain mode the interceptor rewrites it once a tenant is known.
  static String get baseUrl => baseUrlFor(null);

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);
}
