/// Where [envString] reads from: the `.env` assets in a Flutter app, the
/// `.env` files a plain Dart program loaded otherwise.
library;

export 'env_values_from_files.dart'
    if (dart.library.ui) 'env_values_from_assets.dart';
