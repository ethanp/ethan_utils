import 'env_values.dart';

/// Trimmed non-empty env value, or null.
String? envString(String key) {
  final trimmedValue = envValues[key]?.trim();
  if (trimmedValue == null || trimmedValue.isEmpty) return null;
  return trimmedValue;
}

String envStringOr(String key, String fallback) => envString(key) ?? fallback;

int envIntOr(String key, int fallback) {
  final raw = envString(key);
  if (raw == null) return fallback;
  return int.tryParse(raw) ?? fallback;
}
