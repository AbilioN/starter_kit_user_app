import 'package:flutter/foundation.dart';

/// Where the platform API lives and how the customer portal reaches the CRM
/// (root docs/29 §2, §4.4).
///
/// Everything here comes from `--dart-define`, so one build can be pointed at
/// any stack without editing code:
///
/// ```bash
/// flutter run \
///   --dart-define=PLATFORM_URL=http://localhost:8010 \
///   --dart-define=PORTAL_TENANT_QUERY=true
/// ```
///
/// **Android emulator.** The emulator reaches the developer machine at the
/// fixed alias `10.0.2.2`, never at `localhost` (which is the emulator itself).
/// The platform also hands out `http://localhost:8006/api/portal/v1` as each
/// business's portal address, so pointing PLATFORM_URL at 10.0.2.2 is not
/// enough. Pass `--dart-define=LOOPBACK_HOST=10.0.2.2` instead: every
/// `localhost` / `127.0.0.1` host the app is given, the platform URL included,
/// is rewritten to it. An iOS simulator and Flutter web share the host's
/// loopback and need nothing.
class PlatformConfig {
  /// The platform API root, without a trailing slash.
  static const String _platformUrl = String.fromEnvironment(
    'PLATFORM_URL',
    defaultValue: 'http://localhost:8010',
  );

  /// Replaces `localhost` / `127.0.0.1` in every URL the app uses. Empty means
  /// "leave URLs alone".
  static const String loopbackHost = String.fromEnvironment('LOOPBACK_HOST');

  /// Whether CRM portal calls carry `?tenant=<subdomain>`.
  ///
  /// The CRM honours the query parameter only in `local`/`testing`; in
  /// production the tenant is the subdomain of the `api_base_url` the platform
  /// returns. So the default follows the build mode: on in debug and profile,
  /// off in release.
  static const bool portalTenantInQuery =
      bool.hasEnvironment('PORTAL_TENANT_QUERY')
          ? bool.fromEnvironment('PORTAL_TENANT_QUERY')
          : !kReleaseMode;

  static String get platformUrl => rewriteLoopback(_stripSlash(_platformUrl));

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  /// `http://localhost:8006/x` → `http://10.0.2.2:8006/x` when [loopbackHost]
  /// is set. Anything else is returned unchanged.
  static String rewriteLoopback(String url, {String? host}) {
    final alias = host ?? loopbackHost;
    if (alias.isEmpty) return url;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) return url;
    if (uri.host != 'localhost' && uri.host != '127.0.0.1') return url;
    return uri.replace(host: alias).toString();
  }

  static String _stripSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
