import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Libbi: an open book with a face.
class AppLibbi extends StatelessWidget {
  const AppLibbi({
    super.key,
    this.size = 32,
    this.background = AppColors.primary,
    this.color = AppColors.onPrimary,
    this.isSad = false,
  });

  final double size;
  final Color background;
  final Color color;

  /// The smile turns upside down, for goodbyes.
  final bool isSad;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _LibbiPainter(background, color, isSad: isSad),
      ),
    );
  }
}

class _LibbiPainter extends CustomPainter {
  const _LibbiPainter(this.background, this.color, {this.isSad = false});

  final Color background;
  final Color color;
  final bool isSad;

  @override
  void paint(Canvas canvas, Size size) {
    final face = Paint()..color = background;
    canvas
      ..scale(size.width / 48)
      ..drawRRect(RRect.fromLTRBR(0, 0, 48, 48, const Radius.circular(16)), face)
      ..drawPath(
        Path()
          ..moveTo(24, 17)
          ..cubicTo(20, 13.6, 15, 13, 11, 14)
          ..lineTo(11, 32)
          ..cubicTo(15, 31, 20, 31.6, 24, 35)
          ..cubicTo(28, 31.6, 33, 31, 37, 32)
          ..lineTo(37, 14)
          ..cubicTo(33, 13, 28, 13.6, 24, 17)
          ..close(),
        Paint()..color = color,
      )
      ..drawCircle(const Offset(18, 24), 2.1, face)
      ..drawCircle(const Offset(30, 24), 2.1, face)
      ..drawPath(
        Path()
          ..moveTo(21, isSad ? 30.2 : 28.6)
          ..cubicTo(22.8, isSad ? 28.7 : 30.1, 25.2, isSad ? 28.7 : 30.1, 27, isSad ? 30.2 : 28.6),
        Paint()
          ..color = background
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_LibbiPainter oldDelegate) =>
      oldDelegate.background != background || oldDelegate.color != color || oldDelegate.isSad != isSad;
}
