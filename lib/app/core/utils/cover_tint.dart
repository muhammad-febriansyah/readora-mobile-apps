import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Colors derived from the main color of a cover.
abstract final class CoverTint {
  /// A light backdrop on which dark text stays readable.
  static Color soft(Color color) => _with(color, maxSaturation: 0.55, lightness: 0.86);

  /// A dark shade for the shadow under a cover and the dots below it.
  static Color deep(Color color) => _with(color, maxSaturation: 0.6, lightness: 0.3);

  /// The color at a carousel position that may lie between two items. Follows
  /// the bounce at both ends without leaving the list.
  static Color between(List<Color> colors, double page) {
    final last = colors.length - 1;
    final position = page.clamp(0.0, last.toDouble());
    final from = position.floor();

    return Color.lerp(colors[from], colors[math.min(from + 1, last)], position - from)!;
  }

  static Color _with(Color color, {required double maxSaturation, required double lightness}) {
    final hsl = HSLColor.fromColor(color);

    return hsl.withSaturation(math.min(hsl.saturation, maxSaturation)).withLightness(lightness).toColor();
  }
}
