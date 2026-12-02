import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/language_service.dart';

/// A round flag, drawn as vectors so it looks the same on every phone.
class AppFlag extends StatelessWidget {
  const AppFlag({super.key, required this.language, this.size = 24});

  final AppLanguage language;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        // Keeps the white parts visible on a white surface.
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x1F000000), width: 0.5),
        ),
        child: ClipOval(
          child: CustomPaint(size: Size.square(size), painter: _FlagPainter(language)),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.language);

  static const _red = Color(0xFFCE1126);
  static const _white = Color(0xFFFFFFFF);

  final AppLanguage language;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 20);

    switch (language) {
      case AppLanguage.indonesian:
        _fill(canvas, const Rect.fromLTWH(0, 0, 20, 10), const Color(0xFFE70011));
        _fill(canvas, const Rect.fromLTWH(0, 10, 20, 10), _white);
      case AppLanguage.english:
        _paintBritain(canvas);
      case AppLanguage.malay:
        _paintMalaysia(canvas);
    }
  }

  void _paintBritain(Canvas canvas) {
    const red = Color(0xFFC8102E);
    const center = Offset(10, 10);

    _fill(canvas, const Rect.fromLTWH(0, 0, 20, 20), const Color(0xFF012169));

    // A round flag shows the middle of a wide one, so the diagonals are flat.
    for (final (color, width) in const [(_white, 4.0), (red, 1.6)]) {
      final line = Paint()
        ..color = color
        ..strokeWidth = width;

      for (final corner in const [Offset(-5, 0), Offset(25, 0), Offset(-5, 20), Offset(25, 20)]) {
        canvas.drawLine(center, corner, line);
      }
    }

    _fill(canvas, const Rect.fromLTWH(7, 0, 6, 20), _white);
    _fill(canvas, const Rect.fromLTWH(0, 7, 20, 6), _white);
    _fill(canvas, const Rect.fromLTWH(8.2, 0, 3.6, 20), red);
    _fill(canvas, const Rect.fromLTWH(0, 8.2, 20, 3.6), red);
  }

  void _paintMalaysia(Canvas canvas) {
    const blue = Color(0xFF010066);
    const yellow = Color(0xFFFFCC00);
    const stripe = 20 / 14;

    _fill(canvas, const Rect.fromLTWH(0, 0, 20, 20), _white);

    for (var index = 0; index < 14; index += 2) {
      _fill(canvas, Rect.fromLTWH(0, index * stripe, 20, stripe), _red);
    }

    _fill(canvas, const Rect.fromLTWH(0, 0, 13, stripe * 8), blue);
    canvas
      ..drawCircle(const Offset(5.6, 5.9), 3.7, Paint()..color = yellow)
      ..drawCircle(const Offset(6.8, 5.9), 3.1, Paint()..color = blue)
      ..drawPath(_star(const Offset(8.9, 5.9), 3, 1.5, 14), Paint()..color = yellow);
  }

  static void _fill(Canvas canvas, Rect rect, Color color) => canvas.drawRect(rect, Paint()..color = color);

  static Path _star(Offset center, double outer, double inner, int points) => Path()
    ..addPolygon([
      for (var index = 0; index < points * 2; index++)
        center + Offset.fromDirection(math.pi * index / points - math.pi / 2, index.isEven ? outer : inner),
    ], true);

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) => oldDelegate.language != language;
}
