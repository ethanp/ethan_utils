import 'package:flutter/painting.dart';

/// Width after [TextPainter.layout], not a character count. Pass the
/// widget's `MediaQuery.textScalerOf(context)` as [textScaler] when the text
/// is shown in a [Text], which applies the system text size.
extension StringLaidOutWidth on String {
  double laidOutWidth(
    TextStyle style, {
    int maxLines = 1,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(text: this, style: style),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      textScaler: textScaler,
    )..layout();
    return textPainter.width;
  }
}

/// Widest [laidOutWidth] among the strings.
extension StringsWidestLaidOutWidth on Iterable<String> {
  double widestLaidOutWidth(
    TextStyle style, {
    int maxLines = 1,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    var widest = 0.0;
    for (final text in this) {
      final width = text.laidOutWidth(
        style,
        maxLines: maxLines,
        textScaler: textScaler,
      );
      if (width > widest) widest = width;
    }
    return widest;
  }
}
