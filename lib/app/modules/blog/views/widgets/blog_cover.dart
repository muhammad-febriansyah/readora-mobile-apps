import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/blog.dart';

/// The cover of a post, or a soft color with an icon when it has none.
class BlogCover extends StatelessWidget {
  const BlogCover({super.key, required this.post, required this.height, this.width, this.radius = 16});

  final BlogPost post;
  final double height;

  /// Fills the width when null.
  final double? width;
  final double radius;

  static const _looks = [
    (AppColors.accent, AppColors.onAccent, Iconsax.book_1),
    (Color(0xFFEDE9FE), Color(0xFF5B21B6), Iconsax.message_text),
    (Color(0xFFFEF3C7), Color(0xFF92400E), Iconsax.edit_2),
    (AppColors.info, AppColors.onInfo, Iconsax.headphone),
    (Color(0xFFFCE7F3), Color(0xFF9D174D), Iconsax.lamp_on),
  ];

  @override
  Widget build(BuildContext context) {
    // The same post always gets the same look.
    final (background, foreground, icon) =
        _looks[post.slug.codeUnits.fold(0, (sum, unit) => sum + unit) % _looks.length];
    final source = Get.find<AppConfig>().mediaUrl(post.coverUrl);
    final fallback = AppBookPattern(
      color: background,
      patternColor: foreground.withValues(alpha: 0.1),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: EdgeInsets.fromLTRB(0, 0, height * 0.12, height * 0.08),
          child: Icon(icon, size: height * 0.5, color: foreground.withValues(alpha: 0.6)),
        ),
      ),
    );

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width ?? double.infinity,
          height: height,
          child: source == null
              ? fallback
              : Image.network(
                  source,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => fallback,
                  frameBuilder: (_, child, frame, wasLoaded) =>
                      wasLoaded || frame != null ? child : ColoredBox(color: background),
                ),
        ),
      ),
    );
  }
}

/// "28 November 2026 · 4 menit baca".
String blogMeta(BlogPost post, {bool isShort = false}) {
  final date = post.publishedAt;
  final minutes = '@minutes menit baca'.trParams({'minutes': '${post.readingMinutes}'});

  if (date == null) {
    return minutes;
  }

  return '${isShort ? DateText.dayMonth(date) : DateText.dayMonthYear(date)} · $minutes';
}
