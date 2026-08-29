import 'package:shared_preferences/shared_preferences.dart';

/// Which workspace (tenant) this session belongs to.
///
/// The backend is database-per-tenant: every request has to say which workspace
/// it is for, or it is answered with `Tenant not found.` before authentication
/// is even attempted. So the tenant is a *precondition* for the session, not a
/// preference — it has to be known before the first call, and it outlives the
/// auth token (logging out does not change which workspace you belong to).
///
/// Deliberately shaped like [TokenService]: same storage, same lifecycle, and
/// the two are read together on every request.
abstract class TenantService {
  Future<void> saveTenant(String slug);
  Future<String?> getTenant();
  Future<void> clearTenant();
  Future<bool> hasTenant();

  /// Turns what a person typed into the slug the backend stores.
  String normalize(String input);
}

class TenantServiceImpl implements TenantService {
  static const String _tenantKey = 'tenant_slug';
  final SharedPreferences _prefs;

  TenantServiceImpl(this._prefs);

  @override
  Future<void> saveTenant(String slug) async {
    await _prefs.setString(_tenantKey, normalize(slug));
  }

  @override
  Future<String?> getTenant() async {
    final slug = _prefs.getString(_tenantKey);
    return (slug == null || slug.isEmpty) ? null : slug;
  }

  @override
  Future<void> clearTenant() async {
    await _prefs.remove(_tenantKey);
  }

  @override
  Future<bool> hasTenant() async => await getTenant() != null;

  /// Best-effort, and only ever narrowing: `tenants.subdomain` is matched
  /// exactly on the backend, so "Tenant A", "tenant-a" and " TENANT A " must
  /// all end up as `tenant-a` or a person who typed their workspace name
  /// correctly is told it does not exist.
  ///
  /// This cannot invent a match — a genuinely wrong name still fails, and it
  /// should. It only removes the ways of writing the *right* name that a
  /// person would reasonably expect to work.
  @override
  String normalize(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_]+'), '-')
        .replaceAll(RegExp(r'[^a-z0-9-]'), '')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }
}
