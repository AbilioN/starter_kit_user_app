/// Lenient readers for JSON from the platform and the CRM.
///
/// The two servers are being built at the same time as this app, so the models
/// read the contract defensively: an id may arrive as a number or a string, a
/// count as `"3"`, a missing list as null. A value of the wrong shape becomes
/// the field's empty value instead of a crash; a body that is not an object at
/// all is a [FormatException], which the repositories report as a bad answer.
library;

Map<String, dynamic> asMap(dynamic value, [String what = 'object']) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Expected $what to be an object');
}

Map<String, dynamic>? asMapOrNull(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

List<dynamic> asList(dynamic value) => value is List ? value : const [];

String readString(Map<String, dynamic> json, String key, [String fallback = '']) {
  final value = json[key];
  if (value == null) return fallback;
  return '$value';
}

String? readStringOrNull(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  final text = '$value';
  return text.isEmpty ? null : text;
}

int readInt(Map<String, dynamic> json, String key, [int fallback = 0]) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.round() ?? fallback;
  return fallback;
}

int? readIntOrNull(Map<String, dynamic> json, String key) {
  if (json[key] == null) return null;
  return readInt(json, key);
}

double readDouble(Map<String, dynamic> json, String key, [double fallback = 0]) {
  return toDouble(json[key]) ?? fallback;
}

double? toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

bool readBool(Map<String, dynamic> json, String key, [bool fallback = false]) {
  final value = json[key];
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value == 'true' || value == '1';
  return fallback;
}

DateTime? readDate(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}
