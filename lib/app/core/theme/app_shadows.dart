import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Shadows from the web app. Cards never use one.
abstract final class AppShadows {
  /// Buttons and inputs.
  static const xs = [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2)];

  /// The floating tab bar, which has to stand out from the page behind it.
  static const floating = [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 8), blurRadius: 24)];

  /// The round button in the tab bar: primary at 30%.
  static const centerButton = [BoxShadow(color: Color(0x4D016040), offset: Offset(0, 4), blurRadius: 12)];

  /// The 3px ring around a focused control.
  static List<BoxShadow> focus({bool hasError = false}) => [
    BoxShadow(
      color: (hasError ? AppColors.destructive : AppColors.primary).withValues(alpha: hasError ? 0.2 : 0.5),
      spreadRadius: 3,
    ),
  ];
}
