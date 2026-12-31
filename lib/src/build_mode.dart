/// Flutter's `kDebugMode`, for code that also runs without Flutter.
const bool isDebugBuild =
    !bool.fromEnvironment('dart.vm.product') &&
    !bool.fromEnvironment('dart.vm.profile');
