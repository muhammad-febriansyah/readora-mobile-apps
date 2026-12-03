import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// A heart that is filled when the book is loved. iconsax has no filled heart
/// with a usable code point, so it is drawn.
class AppHeart extends StatelessWidget {
  const AppHeart({super.key, required this.isFilled, this.size = 20, this.color = AppColors.love});

  final bool isFilled;
  final double size;

  /// Of the outline too.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
      child: isFilled
          ? CustomPaint(key: const ValueKey(true), size: Size.square(size), painter: _HeartPainter(color))
          : Icon(Iconsax.heart, key: const ValueKey(false), size: size, color: color),
    );
  }
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        Path()
          ..moveTo(12, 21)
          ..cubicTo(11.6, 21, 11.2, 20.9, 10.9, 20.7)
          ..cubicTo(8, 19.7, 2, 15.8, 2, 8.7)
          ..cubicTo(2, 5.6, 4.5, 3.1, 7.6, 3.1)
          ..cubicTo(9.3, 3.1, 10.9, 3.9, 12, 5.2)
          ..cubicTo(13.1, 3.9, 14.7, 3.1, 16.4, 3.1)
          ..cubicTo(19.5, 3.1, 22, 5.6, 22, 8.7)
          ..cubicTo(22, 15.8, 16, 19.7, 13.1, 20.7)
          ..cubicTo(12.8, 20.9, 12.4, 21, 12, 21)
          ..close(),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_HeartPainter oldDelegate) => oldDelegate.color != color;
}

/// A pill with an icon and a short text, such as the number of hearts.
class AppActionPill extends StatelessWidget {
  const AppActionPill({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.isSelected,
  });

  final String label;
  final String semanticLabel;
  final Widget icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: background,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  icon,
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
