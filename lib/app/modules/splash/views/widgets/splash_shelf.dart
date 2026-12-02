import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Book spines standing on a green shelf at the foot of the splash screen.
/// They grow up one after another, unless the reader turned animations off.
class SplashShelf extends StatelessWidget {
  const SplashShelf({super.key, required this.label});

  /// Shown on the shelf, under the books.
  final String label;

  /// Width, height, and color of each spine, laid out for a 390 dp wide screen.
  static const _spines = [
    (26.0, 150.0, AppColors.primary),
    (32.0, 176.0, _green),
    (22.0, 130.0, _deepGreen),
    (30.0, 160.0, _gold),
    (36.0, 186.0, _green),
    (24.0, 140.0, AppColors.primary),
    (28.0, 168.0, _mint),
    (34.0, 150.0, _deepGreen),
    (22.0, 176.0, _coral),
    (30.0, 138.0, AppColors.primary),
    (26.0, 160.0, _green),
    (32.0, 182.0, _gold),
  ];

  static const _green = Color(0xFF0B7A52);
  static const _deepGreen = Color(0xFF013826);
  static const _gold = Color(0xFFF2C14E);
  static const _mint = Color(0xFFD8E9E0);
  static const _coral = Color(0xFFE07A5F);

  static const _designWidth = 390.0;
  static const _gap = 3.0;
  static const _start = 18.0;
  static const _tallest = 186.0;

  @override
  Widget build(BuildContext context) {
    final isAnimated = !MediaQuery.disableAnimationsOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = constraints.maxWidth / _designWidth;
            final lefts = <double>[];
            var left = _start;
            for (final (width, _, _) in _spines) {
              lefts.add(left);
              left += width + _gap;
            }

            return ExcludeSemantics(
              child: SizedBox(
                height: _tallest * scale,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    for (final (index, (width, height, color)) in _spines.indexed)
                      Positioned(
                        left: lefts[index] * scale,
                        bottom: 0,
                        child: _Spine(
                          width: width * scale,
                          height: height * scale,
                          color: color,
                          delay: isAnimated ? index : null,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10, child: ColoredBox(color: _deepGreen)),
        ColoredBox(
          color: AppColors.primary,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.75)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Spine extends StatelessWidget {
  const _Spine({required this.width, required this.height, required this.color, required this.delay});

  final double width;
  final double height;
  final Color color;

  /// The spine's place in the row, or null to show it at once.
  final int? delay;

  @override
  Widget build(BuildContext context) {
    final isLight = color.computeLuminance() > 0.5;
    final band = isLight ? const Color(0x18000000) : const Color(0x40FFFFFF);
    final spine = Container(
      width: width,
      height: height,
      padding: EdgeInsets.fromLTRB(4, height * 0.11, 4, 0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(5), bottom: Radius.circular(2)),
      ),
      child: Column(
        spacing: 5,
        children: [
          for (var line = 0; line < 2; line++)
            DecoratedBox(
              decoration: BoxDecoration(color: band, borderRadius: BorderRadius.circular(2)),
              child: const SizedBox(width: double.infinity, height: 3),
            ),
        ],
      ),
    );

    if (delay == null) {
      return spine;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + delay! * 70),
      curve: Interval(delay! * 70 / (450 + delay! * 70), 1, curve: Curves.easeOutBack),
      builder: (_, value, child) =>
          Transform(alignment: Alignment.bottomCenter, transform: Matrix4.diagonal3Values(1, value, 1), child: child),
      child: spine,
    );
  }
}
