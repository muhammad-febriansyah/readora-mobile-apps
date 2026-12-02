import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../blog/views/widgets/blog_cover.dart';
import '../../reader/views/widgets/reader_chapter.dart' show HtmlBlocks;
import '../controllers/blog_detail_controller.dart';

/// The cover across the top, the text on a white sheet over it.
class BlogDetailView extends GetView<BlogDetailController> {
  const BlogDetailView({super.key});

  static const _coverHeight = 300.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.card,
        body: Stack(
          children: [
            RefreshIndicator(
              color: AppColors.primary,
              edgeOffset: top,
              onRefresh: controller.reload,
              child: Obx(() {
                final post = controller.post.value;
                final blocks = controller.blocks.value;
                final error = controller.error.value;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  child: Stack(
                    children: [
                      if (post != null)
                        BlogCover(post: post, height: _coverHeight, radius: 0)
                      else
                        const SizedBox(
                          height: _coverHeight,
                          child: ColoredBox(color: AppColors.accent),
                        ),
                      // Keeps the status bar and buttons readable on a light cover.
                      Container(
                        height: top + 90,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x59000000), Color(0x00000000)],
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: _coverHeight - 36),
                        constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height - _coverHeight + 36),
                        padding: EdgeInsets.fromLTRB(22, 24, 22, 32 + MediaQuery.paddingOf(context).bottom),
                        decoration: const BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (post != null) ...[
                              Text(blogMeta(post), style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                              const SizedBox(height: 6),
                              Semantics(
                                header: true,
                                child: Text(
                                  post.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.foreground,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],
                            if (blocks != null)
                              SelectionArea(
                                child: HtmlBlocks(
                                  blocks: blocks,
                                  style: GoogleFonts.poppins(fontSize: 15, height: 1.75, color: AppColors.foreground),
                                  boldOf: (style) => GoogleFonts.poppins(textStyle: style, fontWeight: FontWeight.w600),
                                  accent: AppColors.primary,
                                ),
                              )
                            else if (error != null)
                              AppLoadError(message: error, onRetry: controller.load)
                            else
                              const _Skeleton(),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            Positioned(
              top: top + 6,
              left: 16,
              child: AppRoundButton(
                tooltip: 'Kembali'.tr,
                background: AppColors.card,
                onTap: Get.back<void>,
                child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.foreground),
              ),
            ),
            Positioned(
              top: top + 6,
              right: 16,
              child: AppRoundButton(
                tooltip: 'Bagikan artikel'.tr,
                background: AppColors.card,
                onTap: controller.share,
                child: const Icon(Iconsax.export_1, size: 20, color: AppColors.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat'.tr,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          AppSkeleton(width: double.infinity),
          AppSkeleton(width: double.infinity),
          AppSkeleton(width: 220),
          SizedBox(height: 6),
          AppSkeleton(width: double.infinity),
          AppSkeleton(width: double.infinity),
          AppSkeleton(width: 180),
        ],
      ),
    );
  }
}
