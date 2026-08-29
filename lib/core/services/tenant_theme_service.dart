import 'package:flutter/material.dart';

import 'http_service.dart';

/// A tenant's branding, as returned by `GET /api/tenant/theme`.
///
/// Public and unauthenticated on purpose: the login screen has to be branded
/// before anyone has logged in.
class TenantTheme {
  final String? name;
  final Color? primary;
  final Color? secondary;
  final Color? tertiary;
  final String? logoUrl;
  final Map<String, String> iconUrls;

  const TenantTheme({
    this.name,
    this.primary,
    this.secondary,
    this.tertiary,
    this.logoUrl,
    this.iconUrls = const {},
  });

  static TenantTheme fromJson(Map<String, dynamic> json) {
    final icons = <String, String>{};
    final rawIcons = json['icon_urls'];
    if (rawIcons is Map) {
      rawIcons.forEach((key, value) {
        if (value is String && value.isNotEmpty) icons['$key'] = value;
      });
    }

    return TenantTheme(
      name: json['name'] as String?,
      primary: _color(json['primary_color']),
      secondary: _color(json['secondary_color']),
      tertiary: _color(json['tertiary_color']),
      logoUrl: json['logo_url'] as String?,
      iconUrls: icons,
    );
  }

  /// A square icon for a given context, falling back UP the sizes and finally
  /// to the wide logo — a tenant branded before icon generation existed has no
  /// icons at all, and rendering nothing is worse than rendering the logo
  /// slightly squeezed. Same rule as the web panel's useTenantTheme.
  String? iconUrl([String size = 'medium']) {
    if (iconUrls.isEmpty) return logoUrl;

    const orders = {
      'small': ['small', 'medium', 'large'],
      'medium': ['medium', 'large', 'small'],
      'large': ['large', 'medium', 'small'],
    };

    for (final candidate in orders[size] ?? const ['medium']) {
      final url = iconUrls[candidate];
      if (url != null && url.isNotEmpty) return url;
    }

    return logoUrl;
  }

  /// `#185FA5` and `185FA5` both parse; anything else is treated as absent, so
  /// one malformed value in the panel cannot take the app's colours down with
  /// it.
  static Color? _color(dynamic value) {
    if (value is! String) return null;

    final hex = value.replaceAll('#', '').trim();
    if (hex.length != 6) return null;

    final parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? null : Color(0xFF000000 | parsed);
  }
}

/// Loads and holds the current workspace's branding.
///
/// Lives in core/services beside TokenService and TenantService rather than in
/// a feature module: branding is cross-cutting, has no domain rules, and the
/// whole of it is one public GET.
///
/// **Branding is a progressive enhancement and must never block the app.** A
/// failure here leaves the default palette in place and is swallowed — the same
/// stance the web panel takes. An app that refuses to start because a colour
/// could not be fetched would be a far worse product than an unbranded one.
class TenantThemeService {
  final HttpService _httpService;

  /// A notifier rather than a bloc: MaterialApp is rebuilt directly from it,
  /// and there is no state machine here — just "the branding we know so far".
  final ValueNotifier<TenantTheme?> theme = ValueNotifier<TenantTheme?>(null);

  bool _loading = false;

  TenantThemeService(this._httpService);

  Future<void> load({bool force = false}) async {
    if (_loading || (theme.value != null && !force)) return;
    _loading = true;

    try {
      final response = await _httpService.get('/tenant/theme');
      final data = (response is Map) ? response['data'] : null;

      if (data is Map<String, dynamic>) {
        theme.value = TenantTheme.fromJson(data);
      } else if (data is Map) {
        theme.value = TenantTheme.fromJson(Map<String, dynamic>.from(data));
      }
    } catch (_) {
      // Deliberately silent. No workspace chosen yet, a suspended tenant, no
      // network — none of them are reasons to stop the person from using the
      // app or reaching the login screen.
    } finally {
      _loading = false;
    }
  }

  /// Called when the person switches workspace: the previous tenant's colours
  /// must not linger over another tenant's data.
  void clear() => theme.value = null;
}
