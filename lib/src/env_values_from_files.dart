import 'dart:io';

import 'env_file.dart';

final Map<String, String> _loadedEnvValues = {};

Map<String, String> get envValues => _loadedEnvValues;

/// Loads `.env` files in a program without Flutter. A later file wins, except
/// that an empty value keeps the earlier one.
void loadEnvFiles(Iterable<File> envFiles) {
  for (final envFile in envFiles) {
    for (final MapEntry(:key, :value) in readEnvFile(envFile).entries) {
      if (value.isNotEmpty) _loadedEnvValues[key] = value;
    }
  }
}
