import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../reader/views/widgets/reader_chapter.dart' show HtmlBlocks;
import '../controllers/static_page_controller.dart';

class StaticPageView extends GetView<StaticPageController> {
  const StaticPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final blocks = controller.blocks.value;
      final error = controller.error.value;

      return AppGreenPage(
        greenHeight: 130,
        onRefresh: controller.reload,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: AppPageBar(title: controller.title.value ?? ''),
        ),
        children: [
          AppPageCard(
            minHeight: 320,
            child: blocks != null
                ? HtmlBlocks(
                    blocks: blocks,
                    style: GoogleFonts.poppins(fontSize: 14.5, height: 1.7, color: AppColors.foreground),
                    boldOf: (style) => GoogleFonts.poppins(textStyle: style, fontWeight: FontWeight.w600),
                    accent: AppColors.primary,
                  )
                : error != null
                ? AppLoadError(message: error, onRetry: controller.load)
                : const AppLoadingMore(),
          ),
        ],
      );
    });
  }
}
