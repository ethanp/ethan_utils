import 'dart:io';

/// The `KEY=value` lines of [envFile], empty when there is no such file.
/// Blank lines and `#` comments are skipped; a value wrapped in quotes loses
/// them.
Map<String, String> readEnvFile(File envFile) {
  if (!envFile.existsSync()) return {};
  final values = <String, String>{};
  for (final line in envFile.readAsLinesSync()) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final separator = trimmed.indexOf('=');
    if (separator <= 0) continue;
    var value = trimmed.substring(separator + 1).trim();
    final isQuoted =
        value.length >= 2 &&
        (value.startsWith('"') || value.startsWith("'")) &&
        value.endsWith(value[0]);
    if (isQuoted) value = value.substring(1, value.length - 1);
    values[trimmed.substring(0, separator).trim()] = value;
  }
  return values;
}
