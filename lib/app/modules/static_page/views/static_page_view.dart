import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/widgets.dart';
import '../../reader/views/widgets/reader_chapter.dart' show HtmlBlocks;
import '../controllers/static_page_controller.dart';

/// A legal page: its title on the green, the text in a white card that
/// stands on the edge of it.
class StaticPageView extends GetView<StaticPageController> {
  const StaticPageView({super.key});

  /// How far the green reaches behind the card.
  static const _overlap = 28.0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final blocks = controller.blocks.value;
      final error = controller.error.value;

      return AppGreenPage(
        // The header draws its own green, so it grows with a long title or large text.
        greenHeight: 0,
        onRefresh: controller.reload,
        header: _Header(
          title: controller.title.value,
          updatedAt: controller.updatedAt.value,
          isLoading: blocks == null && error == null,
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

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.updatedAt, required this.isLoading});

  final String? title;
  final DateTime? updatedAt;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -top - 400,
          left: 0,
          right: 0,
          bottom: -StaticPageView._overlap,
          child: const AppGreenBackdrop(),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageBar(title: ''),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    const _LegalPill(),
                    if (title case final title? when title.isNotEmpty)
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      )
                    else if (isLoading)
                      const AppSkeleton(width: 200, height: 26),
                    if (updatedAt case final updatedAt?)
                      Text(
                        'Diperbarui @date'.trParams({'date': DateText.dayMonthYear(updatedAt)}),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.8)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegalPill extends StatelessWidget {
  const _LegalPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: AppColors.onPrimary.withValues(alpha: 0.15), borderRadius: AppRadius.fullAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          const Icon(Iconsax.shield_tick, size: 14, color: AppColors.onPrimary),
          Text(
            'Legal'.tr,
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }
}
