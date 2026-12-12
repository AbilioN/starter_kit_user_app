import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The platform session's tokens (root docs/29 §3.1).
///
/// The access token lives 15 minutes; the refresh token 30 days and is
/// **rotated on every use** — the platform answers each refresh with a new
/// pair and treats a second use of the old refresh token as theft, revoking
/// the whole chain. So the pair is always stored together, and the new refresh
/// token replaces the old one before anything else happens.
class SessionTokens {
  final String accessToken;
  final String refreshToken;

  /// When the access token stops working, by this device's clock.
  final DateTime accessExpiresAt;

  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
  });

  /// Reads `{ access_token, refresh_token, expires_in }` (verify, login and
  /// refresh all answer it). A missing `expires_in` is taken as the contract's
  /// 15 minutes.
  factory SessionTokens.fromJson(Map<String, dynamic> json, DateTime now) {
    final access = json['access_token'];
    final refresh = json['refresh_token'];
    if (access is! String || access.isEmpty || refresh is! String || refresh.isEmpty) {
      throw const FormatException('The answer carries no session tokens');
    }
    final expiresIn = json['expires_in'];
    final seconds = expiresIn is num
        ? expiresIn.toInt()
        : int.tryParse('${expiresIn ?? ''}') ?? 900;
    return SessionTokens(
      accessToken: access,
      refreshToken: refresh,
      accessExpiresAt: now.add(Duration(seconds: seconds)),
    );
  }
}

/// Where the session is kept between launches.
abstract class SessionStore {
  Future<SessionTokens?> read();
  Future<void> write(SessionTokens tokens);
  Future<void> clear();
}

/// Keychain on iOS, Keystore-backed AES on Android: refresh tokens are 30-day
/// credentials and do not belong in plain preferences.
class SecureSessionStore implements SessionStore {
  static const _access = 'platform_access_token';
  static const _refresh = 'platform_refresh_token';
  static const _expires = 'platform_access_expires_at';

  final FlutterSecureStorage _storage;

  SecureSessionStore([FlutterSecureStorage? storage])
      // The plugin's defaults: Keystore-wrapped AES-GCM on Android (its
      // EncryptedSharedPreferences mode is deprecated), Keychain on iOS.
      : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<SessionTokens?> read() async {
    try {
      final access = await _storage.read(key: _access);
      final refresh = await _storage.read(key: _refresh);
      final expires = await _storage.read(key: _expires);
      if (access == null || refresh == null) return null;
      return SessionTokens(
        accessToken: access,
        refreshToken: refresh,
        accessExpiresAt: DateTime.tryParse(expires ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
    } catch (_) {
      // A keystore that cannot be read (restored backup, changed lock screen)
      // means no session, never a crash at startup.
      return null;
    }
  }

  @override
  Future<void> write(SessionTokens tokens) async {
    await _storage.write(key: _access, value: tokens.accessToken);
    await _storage.write(key: _refresh, value: tokens.refreshToken);
    await _storage.write(key: _expires, value: tokens.accessExpiresAt.toUtc().toIso8601String());
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
    await _storage.delete(key: _expires);
  }
}

/// Keeps the session in memory only: tests, and platforms without a keystore.
class InMemorySessionStore implements SessionStore {
  SessionTokens? tokens;

  InMemorySessionStore([this.tokens]);

  @override
  Future<SessionTokens?> read() async => tokens;

  @override
  Future<void> write(SessionTokens tokens) async => this.tokens = tokens;

  @override
  Future<void> clear() async => tokens = null;
}
