import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language the app speaks: en, pt, es or fr (root docs/29 §6).
///
/// Signed in, it follows the account's `locale`; signed out, the last one
/// chosen on this device, or the device's own when that is supported. Null
/// means "let Flutter resolve it from the device".
class LocaleController {
  static const supported = ['en', 'pt', 'es', 'fr'];
  static const _key = 'app_locale';

  final SharedPreferences _prefs;
  final ValueNotifier<Locale?> locale;

  LocaleController(this._prefs) : locale = ValueNotifier(_read(_prefs));

  static Locale? _read(SharedPreferences prefs) {
    final code = prefs.getString(_key);
    return (code != null && supported.contains(code)) ? Locale(code) : null;
  }

  /// The language code requests should carry in `Accept-Language`.
  String get languageTag {
    final explicit = locale.value?.languageCode;
    if (explicit != null) return explicit;
    final device = PlatformDispatcher.instance.locale.languageCode;
    return supported.contains(device) ? device : 'en';
  }

  Future<void> set(String code) async {
    if (!supported.contains(code)) return;
    if (locale.value?.languageCode == code) return;
    locale.value = Locale(code);
    await _prefs.setString(_key, code);
  }
}
