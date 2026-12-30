/// Smooths a series by averaging each value with its neighbors on both sides,
/// [passCount] times over.
///
/// At the ends the window shifts inward instead of shrinking, so every output
/// averages the same number of samples and the newest values are no noisier
/// than the rest. A series shorter than one window becomes its flat average.
class const CenteredMovingAverage({
  /// How many samples each side of a value count towards its average.
  required final int halfWindow,
  required final int passCount,
}) {
  List<double> smoothValues(List<double> values) {
    var smoothedValues = values;
    for (var pass = 0; pass < passCount; pass++) {
      smoothedValues = _onePass(smoothedValues);
    }
    return smoothedValues;
  }

  List<double> _onePass(List<double> values) {
    if (values.isEmpty) return const [];
    final lastIndex = values.length - 1;
    final fullSpan = 2 * halfWindow + 1;
    final prefixSums = List<double>.filled(values.length + 1, 0);
    for (var index = 0; index < values.length; index++) {
      prefixSums[index + 1] = prefixSums[index] + values[index];
    }
    return List.generate(values.length, (index) {
      if (values.length < fullSpan) {
        return prefixSums[values.length] / values.length;
      }
      var firstIndex = index - halfWindow;
      var lastWindowIndex = index + halfWindow;
      if (firstIndex < 0) {
        firstIndex = 0;
        lastWindowIndex = fullSpan - 1;
      } else if (lastWindowIndex > lastIndex) {
        lastWindowIndex = lastIndex;
        firstIndex = lastWindowIndex - fullSpan + 1;
      }
      return (prefixSums[lastWindowIndex + 1] - prefixSums[firstIndex]) /
          (lastWindowIndex - firstIndex + 1);
    });
  }
}
