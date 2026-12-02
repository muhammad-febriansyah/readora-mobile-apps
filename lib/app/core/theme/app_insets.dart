import 'package:flutter/widgets.dart';

/// Padding for page content.
abstract final class AppInsets {
  static const gutter = 16.0;

  /// For scrolling pages. The last item can scroll clear of the floating tab
  /// bar or the system bar. Do not wrap the list in a bottom `SafeArea`, or it
  /// cannot pass behind the bar.
  static EdgeInsets page(BuildContext context) =>
      EdgeInsets.fromLTRB(gutter, gutter, gutter, gutter + MediaQuery.paddingOf(context).bottom);
}
