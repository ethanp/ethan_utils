import 'dart:async';

/// Flutter's `ChangeNotifier`, for code that also runs without Flutter.
class ChangeListeners() {
  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  /// Calls every listener. One that throws is reported to the zone and does
  /// not keep the others from being called.
  void notifyListeners() {
    for (final listener in List.of(_listeners)) {
      try {
        listener();
      } catch (error, stackTrace) {
        Zone.current.handleUncaughtError(error, stackTrace);
      }
    }
  }
}
