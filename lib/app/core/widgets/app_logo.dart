import 'package:get/get.dart' show Get, Inst, Obx;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../services/site_service.dart';
import '../theme/app_colors.dart';

/// The logo from the web settings. Shows the site name while there is no logo
/// or it cannot be loaded.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 48, this.maxWidth = 160});

  final double height;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final site = Get.find<SiteService>();

    return Obx(() {
      final name = site.settings.value.name;
      final url = site.logoUrl;
      final bytes = site.logoBytes.value;
      final fallback = Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          textStyle: Theme.of(context).textTheme.headlineSmall,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      );

      // Takes no more room than the logo needs, and never jumps while it loads.
      Widget untilReady(BuildContext _, Widget child, int? frame, bool wasLoaded) =>
          wasLoaded || frame != null ? child : SizedBox(height: height);

      final Widget logo;
      if (bytes != null) {
        logo = Image.memory(
          bytes,
          height: height,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          semanticLabel: name,
          errorBuilder: (_, _, _) => fallback,
          frameBuilder: untilReady,
        );
      } else if (url != null) {
        logo = Image.network(
          url,
          key: ValueKey(url),
          height: height,
          fit: BoxFit.contain,
          semanticLabel: name,
          errorBuilder: (_, _, _) => fallback,
          frameBuilder: untilReady,
        );
      } else {
        logo = fallback;
      }

      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: height, maxWidth: maxWidth),
        child: Center(widthFactor: 1, heightFactor: 1, child: logo),
      );
    });
  }
}
