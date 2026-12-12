import 'dart:ui';

/// `#RGB`, `#RRGGBB` and `#RRGGBBAA` (the plan format's colours, docs/28
/// §4.2) and `rgba(r, g, b, a)` (the panel's defaults). Anything else is
/// null, so one malformed value never breaks a drawing.
Color? parseHexColor(String? value) {
  if (value == null) return null;
  final text = value.trim();
  if (text.startsWith('rgb')) return _parseRgb(text);

  var hex = text.startsWith('#') ? text.substring(1) : text;
  if (hex.length == 3) hex = hex.split('').map((c) => '$c$c').join();
  if (hex.length != 6 && hex.length != 8) return null;
  final parsed = int.tryParse(hex, radix: 16);
  if (parsed == null) return null;
  if (hex.length == 6) return Color(0xFF000000 | parsed);
  // RRGGBBAA → AARRGGBB
  final alpha = parsed & 0xFF;
  return Color((alpha << 24) | (parsed >> 8));
}

Color? _parseRgb(String text) {
  final match = RegExp(r'rgba?\(([^)]*)\)').firstMatch(text);
  if (match == null) return null;
  final parts = match.group(1)!.split(',').map((s) => s.trim()).toList();
  if (parts.length < 3) return null;
  final r = int.tryParse(parts[0]);
  final g = int.tryParse(parts[1]);
  final b = int.tryParse(parts[2]);
  if (r == null || g == null || b == null) return null;
  final a = parts.length > 3 ? (double.tryParse(parts[3]) ?? 1) : 1.0;
  return Color.fromARGB((a.clamp(0, 1) * 255).round(), r, g, b);
}
