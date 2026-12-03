import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Many small line drawings of books behind a page. Drawn as vectors, so they
/// stay sharp on every screen and need no image files.
class AppBookPattern extends StatelessWidget {
  const AppBookPattern({
    super.key,
    required this.child,
    this.color = AppColors.patternBackground,
    this.patternColor = AppColors.splashPattern,
  });

  final Widget child;
  final Color color;
  final Color patternColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: ExcludeSemantics(child: CustomPaint(painter: _BookPatternPainter(patternColor))),
          ),
          child,
        ],
      ),
    );
  }
}

class _BookPatternPainter extends CustomPainter {
  const _BookPatternPainter(this.color);

  static const _cell = 58.0;
  static const _iconSize = 24.0;

  /// Gentle tilts that repeat, so the pattern looks scattered but never changes.
  static const _tilts = [-0.3, 0.2, 0.0, 0.35, -0.15];

  static final _icons = [_openBook(), _closedBook(), _bookStack(), _bookmark()];

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final columns = (size.width / _cell).ceil() + 1;
    final rows = (size.height / _cell).ceil() + 1;

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final index = row * 3 + column;

        canvas
          ..save()
          // Every other row is shifted by half a cell.
          ..translate((column - (row.isOdd ? 0.5 : 0)) * _cell + _cell / 2, row * _cell + _cell / 2)
          ..rotate(_tilts[(index + row) % _tilts.length])
          ..translate(-_iconSize / 2, -_iconSize / 2)
          ..drawPath(_icons[index % _icons.length], paint)
          ..restore();
      }
    }
  }

  static Path _openBook() => Path()
    ..moveTo(12, 7)
    ..cubicTo(10, 5.4, 6.5, 5, 3, 5.5)
    ..lineTo(3, 18)
    ..cubicTo(6.5, 17.5, 10, 18, 12, 19.5)
    ..cubicTo(14, 18, 17.5, 17.5, 21, 18)
    ..lineTo(21, 5.5)
    ..cubicTo(17.5, 5, 14, 5.4, 12, 7)
    ..lineTo(12, 19.5);

  static Path _closedBook() => Path()
    ..addRRect(RRect.fromLTRBR(5, 3, 19, 21, const Radius.circular(2)))
    ..moveTo(8.5, 3)
    ..lineTo(8.5, 21)
    ..moveTo(11.5, 8)
    ..lineTo(16, 8)
    ..moveTo(11.5, 11.5)
    ..lineTo(16, 11.5);

  static Path _bookStack() => Path()
    ..addRRect(RRect.fromLTRBR(3, 15.5, 20, 20, const Radius.circular(1)))
    ..addRRect(RRect.fromLTRBR(5, 10, 21, 14.5, const Radius.circular(1)))
    ..addRRect(RRect.fromLTRBR(4, 4.5, 18, 9, const Radius.circular(1)))
    ..moveTo(7, 15.5)
    ..lineTo(7, 20)
    ..moveTo(17, 10)
    ..lineTo(17, 14.5);

  static Path _bookmark() => Path()
    ..moveTo(7, 3.5)
    ..lineTo(17, 3.5)
    ..lineTo(17, 20.5)
    ..lineTo(12, 16.5)
    ..lineTo(7, 20.5)
    ..close();

  @override
  bool shouldRepaint(_BookPatternPainter oldDelegate) => oldDelegate.color != color;
}
