import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/site_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/highlight.dart';

enum HighlightCardStyle {
  green('Hijau', isSerif: true),
  marker('Stabilo', isSerif: false),
  page('Halaman', isSerif: true),
  bold('Tegas', isSerif: false),
  libbi('Libbi', isSerif: false);

  const HighlightCardStyle(this.label, {required this.isSerif});

  /// Not translated yet.
  final String label;
  final bool isSerif;
}

/// A marked passage as a picture. It always says that the words come from a
/// summary of Readora, so no one takes them for a quote of the author. The cover
/// of the book is not on it.
class HighlightCard extends StatelessWidget {
  const HighlightCard({
    super.key,
    required this.text,
    required this.bookTitle,
    required this.chapterTitle,
    required this.style,
    required this.color,
    required this.isSquare,
    required this.isSerif,
  });

  static const _width = 270.0;
  static const _storyHeight = 480.0;
  static const _paper = Color(0xFFFFFDF7);

  final String text;
  final String bookTitle;

  /// Null when the reader hides it.
  final String? chapterTitle;
  final HighlightCardStyle style;
  final HighlightColor color;
  final bool isSquare;
  final bool isSerif;

  Color get _ink => switch (style) {
    HighlightCardStyle.green || HighlightCardStyle.bold => AppColors.onPrimary,
    HighlightCardStyle.marker => const Color(0xFF1C1917),
    HighlightCardStyle.page => const Color(0xFF2B2416),
    HighlightCardStyle.libbi => const Color(0xFF0B3B2A),
  };

  Color get _brand => switch (style) {
    HighlightCardStyle.green || HighlightCardStyle.bold => AppColors.onPrimary,
    HighlightCardStyle.page => const Color(0xFF5B4319),
    _ => AppColors.primary,
  };

  /// What lies behind the words, also as the small preview of the style.
  static Widget backdrop(HighlightCardStyle style, HighlightColor color) => switch (style) {
    HighlightCardStyle.green => const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A7A54), Color(0xFF013D29)],
        ),
      ),
    ),
    HighlightCardStyle.marker => ColoredBox(
      color: const Color(0xFFFBFAF6),
      child: Align(child: Container(height: 13, color: color.fill)),
    ),
    HighlightCardStyle.page => const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9DCC4), Color(0xFFD9C39B)],
        ),
      ),
    ),
    HighlightCardStyle.bold => const ColoredBox(color: Color(0xFF1B2C44)),
    HighlightCardStyle.libbi => const ColoredBox(color: AppColors.accent),
  };

  TextStyle _words(double size) {
    final base = TextStyle(fontSize: size, height: style == HighlightCardStyle.bold ? 1.2 : 1.42, color: _ink);
    final weight = style == HighlightCardStyle.page ? FontWeight.w500 : FontWeight.w600;

    return isSerif
        ? GoogleFonts.lora(textStyle: base, fontWeight: weight)
        : GoogleFonts.poppins(textStyle: base, fontWeight: weight);
  }

  /// The same words in every style. Only colors differ.
  TextSpan _span(double size) {
    final words = _words(size);
    // The second half stands out, but only where the sentence really has two.
    final split = text.indexOf('; ');

    return switch (style) {
      HighlightCardStyle.marker => TextSpan(
        text: text,
        style: words.copyWith(backgroundColor: color.fill),
      ),
      HighlightCardStyle.bold when split > 0 => TextSpan(
        style: words,
        children: [
          TextSpan(text: text.substring(0, split + 2)),
          TextSpan(
            text: text.substring(split + 2),
            style: words.copyWith(color: const Color(0xFF8FB5E6)),
          ),
        ],
      ),
      _ => TextSpan(text: text, style: words),
    };
  }

  double get _largest => switch (style) {
    HighlightCardStyle.bold => 30,
    HighlightCardStyle.page || HighlightCardStyle.libbi => 20,
    _ => 24,
  };

  @override
  Widget build(BuildContext context) {
    // A picture has one size, so the text ignores the size the reader chose.
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: _width,
        height: isSquare ? _width : _storyHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (style == HighlightCardStyle.marker)
              const ColoredBox(color: Color(0xFFFBFAF6))
            else
              backdrop(style, color),
            if (style == HighlightCardStyle.green)
              const AppBookPattern(
                color: Colors.transparent,
                patternColor: Color(0x12FFFFFF),
                child: SizedBox.expand(),
              ),
            Padding(
              padding: EdgeInsets.all(isSquare ? 18 : 24),
              child: switch (style) {
                HighlightCardStyle.page => _page(),
                HighlightCardStyle.libbi => _libbi(),
                _ => _plain(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _plain() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (chapterTitle != null)
        _chapter()
      else if (style == HighlightCardStyle.green)
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 36,
            height: 5,
            decoration: BoxDecoration(color: AppColors.chartSoft, borderRadius: BorderRadius.circular(9)),
          ),
        ),
      SizedBox(height: isSquare ? 8 : 16),
      Expanded(child: _text()),
      SizedBox(height: isSquare ? 8 : 16),
      if (style == HighlightCardStyle.bold) ...[
        Container(height: 1, color: AppColors.onPrimary.withValues(alpha: 0.18)),
        const SizedBox(height: 12),
      ],
      _footer(),
    ],
  );

  Widget _page() => Column(
    children: [
      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(22, isSquare ? 14 : 24, 18, isSquare ? 12 : 18),
              decoration: const BoxDecoration(
                color: _paper,
                borderRadius: BorderRadius.horizontal(left: Radius.circular(6), right: Radius.circular(16)),
                boxShadow: [
                  BoxShadow(color: Color(0x665B4319), offset: Offset(0, 18), blurRadius: 26, spreadRadius: -14),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (chapterTitle != null) Padding(padding: const EdgeInsets.only(right: 30), child: _chapter()),
                  Expanded(child: _text()),
                  const SizedBox(height: 8),
                  _source(),
                ],
              ),
            ),
            Positioned(
              right: 18,
              top: 0,
              child: ClipPath(
                clipper: const _RibbonClipper(),
                child: const ColoredBox(color: Color(0xFFA9583C), child: SizedBox(width: 18, height: 36)),
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: isSquare ? 8 : 14),
      _name(14),
    ],
  );

  Widget _libbi() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (chapterTitle != null) ...[_chapter(), const SizedBox(height: 8)],
      Expanded(
        child: Container(
          padding: EdgeInsets.all(isSquare ? 14 : 20),
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
              bottomRight: Radius.circular(24),
              bottomLeft: Radius.circular(8),
            ),
          ),
          child: _text(),
        ),
      ),
      SizedBox(height: isSquare ? 8 : 14),
      Row(
        spacing: 10,
        children: [
          AppLibbi(size: isSquare ? 30 : 40),
          Expanded(
            child: Text('Yang kupelajari hari ini'.tr, style: GoogleFonts.poppins(fontSize: 12, color: _ink)),
          ),
        ],
      ),
      SizedBox(height: isSquare ? 8 : 16),
      _footer(),
    ],
  );

  Widget _text() => _FittingText(spanOf: _span, largest: _largest);

  Widget _chapter() => Text(
    chapterTitle!,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: GoogleFonts.poppins(fontSize: 11, color: _ink.withValues(alpha: 0.75)),
  );

  Widget _footer() => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 10,
    children: [
      Expanded(child: _source()),
      _name(15),
    ],
  );

  Widget _source() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Dari ringkasan @title'.trParams({'title': bookTitle}),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(fontSize: 11.5, height: 1.3, fontWeight: FontWeight.w600, color: _ink),
      ),
      Text(
        'Ditulis @name, bukan kutipan penulis'.trParams({'name': _site}),
        style: GoogleFonts.poppins(fontSize: 9.5, height: 1.4, color: _ink.withValues(alpha: 0.8)),
      ),
    ],
  );

  static String get _site => Get.find<SiteService>().settings.value.name;

  Widget _name(double size) => Text(
    _site,
    style: GoogleFonts.poppins(fontSize: size, height: 1.2, fontWeight: FontWeight.w600, color: _brand),
  );
}

/// The largest letters with which the whole text fits. Never cut off.
class _FittingText extends StatelessWidget {
  const _FittingText({required this.spanOf, required this.largest});

  static const _smallest = 6.0;

  final TextSpan Function(double size) spanOf;
  final double largest;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = largest;

        while (size > _smallest && !_fits(spanOf(size), constraints)) {
          size -= 0.5;
        }

        return Align(alignment: Alignment.centerLeft, child: Text.rich(spanOf(size)));
      },
    );
  }

  static bool _fits(TextSpan span, BoxConstraints constraints) {
    final painter = TextPainter(text: span, textDirection: TextDirection.ltr)..layout(maxWidth: constraints.maxWidth);
    final longestWord = painter.minIntrinsicWidth;
    final height = painter.height;
    painter.dispose();

    // A word that is wider than the card would be broken apart.
    return height <= constraints.maxHeight && longestWord <= constraints.maxWidth;
  }
}

class _RibbonClipper extends CustomClipper<Path> {
  const _RibbonClipper();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(size.width / 2, size.height * 0.78)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_RibbonClipper oldClipper) => false;
}
