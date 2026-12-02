import 'package:material_ui/material_ui.dart';

/// Two buttons side by side, or stacked when large text or a narrow phone would cut their labels.
class AppButtonPair extends StatelessWidget {
  const AppButtonPair({super.key, required this.first, required this.second, this.firstFlex = 4, this.secondFlex = 3});

  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;

  /// The width two labels need at normal text size.
  static const _sideBySide = 240.0;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth / scale < _sideBySide
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [first, second],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(flex: firstFlex, child: first),
                Expanded(flex: secondFlex, child: second),
              ],
            ),
    );
  }
}
