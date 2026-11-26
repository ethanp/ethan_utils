import 'package:flutter/widgets.dart';

/// Width after [TextPainter.layout], not a character count, in exactly
/// [style]. Right for text a painter draws in that style; for text in a
/// [Text] widget use [StringLaidOutWidthIn.laidOutWidthIn], which adds the
/// inherited style and system text size.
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

/// Width of this text in a [Text] at [context]: [style] merged over the
/// inherited [DefaultTextStyle] (which can add letter spacing the bare style
/// lacks), at the system text size.
extension StringLaidOutWidthIn on String {
  double laidOutWidthIn(BuildContext context, TextStyle style) =>
      TextSpan(text: this).laidOutWidthIn(context, style: style);
}

/// Width of this span in a one-line `Text.rich(span, style: style)` at
/// [context], children's own styles included.
extension InlineSpanLaidOutWidthIn on InlineSpan {
  double laidOutWidthIn(BuildContext context, {TextStyle? style}) {
    final textPainter = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.merge(style),
        children: [this],
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: MediaQuery.textScalerOf(context),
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

/// Widest [StringLaidOutWidthIn.laidOutWidthIn] among the strings.
extension StringsWidestLaidOutWidthIn on Iterable<String> {
  double widestLaidOutWidthIn(BuildContext context, TextStyle style) {
    var widest = 0.0;
    for (final text in this) {
      final double width = text.laidOutWidthIn(context, style);
      if (width > widest) widest = width;
    }
    return widest;
  }
}
