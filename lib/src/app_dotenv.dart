import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'logger.dart';

const _log = ELogger('AppDotEnv');

/// Loads the app `.env` asset (optional by default). Keys it leaves out fall
/// back to [defaultsFileName], an env asset shared across apps.
///
/// Apps should declare `.env` under `flutter.assets` and keep the real file
/// gitignored, with a committed `.env.example`.
Future<void> loadAppDotEnv({
  String? defaultsFileName,
  bool isOptional = true,
}) async {
  try {
    // flutter_dotenv keeps the first value per key, and override files are
    // read before [fileName]: `.env` overrides the shared defaults.
    await dotenv.load(
      fileName: defaultsFileName ?? '.env',
      overrideWithFiles: [if (defaultsFileName != null) '.env'],
      isOptional: isOptional,
    );
  } catch (error, stackTrace) {
    _log.error('Failed to load .env', error, stackTrace);
    if (!isOptional) rethrow;
  }
}

/// Trimmed non-empty env value, or null.
String? envString(String key) {
  if (!dotenv.isInitialized) return null;
  final trimmedValue = dotenv.env[key]?.trim();
  if (trimmedValue == null || trimmedValue.isEmpty) return null;
  return trimmedValue;
}

String envStringOr(String key, String fallback) => envString(key) ?? fallback;

int envIntOr(String key, int fallback) {
  final raw = envString(key);
  if (raw == null) return fallback;
  return int.tryParse(raw) ?? fallback;
}
