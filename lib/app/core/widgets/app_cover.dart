import 'package:get/get.dart' show Get, Inst;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';

/// A 2:3 book cover. Shows the title on [color] while there is no image or it
/// cannot be loaded.
class AppCover extends StatelessWidget {
  const AppCover({
    super.key,
    required this.title,
    required this.url,
    required this.width,
    this.color = AppColors.primary,
    this.radius = 10,
    this.heroTag,
  });

  final String title;

  /// As sent by the API.
  final String? url;
  final double width;
  final Color color;
  final double radius;

  /// Lets the cover move to the same cover on the next page. Unique on a page.
  final String? heroTag;

  double get height => width * 1.5;

  @override
  Widget build(BuildContext context) {
    final source = Get.find<AppConfig>().mediaUrl(url);
    final foreground = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : AppColors.foreground;
    final fallback = ColoredBox(
      color: color,
      child: Padding(
        padding: EdgeInsets.all(width * 0.1),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Text(
            title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
            style: GoogleFonts.poppins(
              fontSize: width * 0.12,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );

    final cover = Semantics(
      label: title,
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: source == null
              ? fallback
              : Image.network(
                  source,
                  fit: BoxFit.cover,
                  cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => fallback,
                  frameBuilder: (_, child, frame, wasLoaded) => wasLoaded || frame != null
                      ? child
                      : ColoredBox(color: Color.alphaBlend(color.withValues(alpha: 0.25), AppColors.card)),
                ),
        ),
      ),
    );

    return heroTag == null ? cover : Hero(tag: heroTag!, child: cover);
  }
}
