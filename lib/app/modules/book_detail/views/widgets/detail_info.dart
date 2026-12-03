import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/number_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_detail.dart';
import '../../../../data/models/home_data.dart';
import '../../controllers/book_detail_controller.dart';

/// Title, author, topic, and rating under the cover.
class DetailInfo extends StatelessWidget {
  const DetailInfo({super.key, required this.controller, required this.detail});

  final BookDetailController controller;
  final BookDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rating = detail.rating;
    final category = detail.book.categoryName;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _TitleAndAuthor(book: detail.book),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (category != null)
                Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: () => controller.openCategory(detail),
                    child: AppBadge(label: category),
                  ),
                ),
              if (detail.subCategoryName case final name?) AppBadge(label: name, variant: AppBadgeVariant.secondary),
              AppBadge(
                label: detail.isPremium ? 'Premium'.tr : 'Gratis'.tr,
                icon: detail.isPremium ? Iconsax.crown_1 : null,
                variant: detail.isPremium ? AppBadgeVariant.warning : AppBadgeVariant.success,
              ),
            ],
          ),
          if (rating != null) ...[
            const SizedBox(height: 12),
            Semantics(
              label: 'Rating @rating dari @count penilaian'.trParams({
                'rating': NumberText.decimal(rating),
                'count': NumberText.compact(detail.ratingCount),
              }),
              excludeSemantics: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: EdgeInsets.only(right: 5),
                        child: Icon(Iconsax.star_1, size: 16, color: Color(0xFFB45309)),
                      ),
                    ),
                    TextSpan(
                      text: NumberText.decimal(rating),
                      style: GoogleFonts.poppins(textStyle: text.bodyMedium, fontWeight: FontWeight.w600),
                    ),
                    if (detail.ratingCount > 0)
                      TextSpan(
                        text: '  ${'@count penilaian'.trParams({'count': NumberText.compact(detail.ratingCount)})}',
                        style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                      ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _Pills(controller: controller),
        ],
      ),
    );
  }
}

/// Love, save, and comments, each with its number.
class _Pills extends StatelessWidget {
  const _Pills({required this.controller});

  final BookDetailController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLiked = controller.isLiked.value;
      final isSaved = controller.isSaved.value;
      final likes = NumberText.compact(controller.likesCount.value);
      final comments = NumberText.compact(controller.commentsTotal.value);

      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          AppActionPill(
            label: likes,
            semanticLabel: '@count suka'.trParams({'count': likes}),
            isSelected: isLiked,
            icon: AppHeart(isFilled: isLiked),
            background: AppColors.loveSurface,
            foreground: AppColors.love,
            onTap: controller.toggleLiked,
          ),
          AppActionPill(
            label: isSaved ? 'Tersimpan'.tr : 'Simpan'.tr,
            semanticLabel: isSaved ? 'Hapus dari simpanan'.tr : 'Simpan buku'.tr,
            isSelected: isSaved,
            icon: Icon(isSaved ? Iconsax.archive_tick : Iconsax.archive_add, size: 20, color: AppColors.onAccent),
            background: AppColors.accent,
            foreground: AppColors.onAccent,
            onTap: controller.toggleSaved,
          ),
          AppActionPill(
            label: comments,
            semanticLabel: '@count komentar'.trParams({'count': comments}),
            icon: const Icon(Iconsax.message, size: 20, color: AppColors.foreground),
            background: AppColors.muted,
            foreground: AppColors.foreground,
            onTap: () => controller.showTab(BookTab.comments),
          ),
          AppActionPill(
            label: 'Diskusi'.tr,
            semanticLabel: 'Diskusi dengan Libbi'.tr,
            icon: const Icon(Iconsax.magic_star, size: 20, color: AppColors.foreground),
            background: AppColors.muted,
            foreground: AppColors.foreground,
            onTap: controller.openRoom,
          ),
        ],
      );
    });
  }
}

class _TitleAndAuthor extends StatelessWidget {
  const _TitleAndAuthor({required this.book});

  final BookItem book;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(
            book.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: AppColors.foreground,
            ),
          ),
        ),
        if (book.authors.isNotEmpty)
          Text(
            book.authorLine,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
      ],
    );
  }
}

/// The shape of the sheet while it loads. The title is already known when the
/// page was opened from a list.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key, this.book});

  final BookItem? book;

  @override
  Widget build(BuildContext context) {
    final book = this.book;

    return Semantics(
      label: 'Memuat buku'.tr,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            if (book != null)
              _TitleAndAuthor(book: book)
            else ...const [
              AppSkeleton(width: 220, height: 26),
              SizedBox(height: 10),
              AppSkeleton(width: 130, height: 14),
            ],
            const SizedBox(height: 16),
            const AppSkeleton(width: 180, height: 24, radius: AppRadius.full),
            const SizedBox(height: 24),
            const AppSkeleton(width: double.infinity, height: 48, radius: AppRadius.lg),
            const SizedBox(height: 24),
            const AppSkeleton(width: double.infinity, height: 80, radius: AppRadius.lg),
            const SizedBox(height: 24),
            const AppSkeleton(width: double.infinity),
            const SizedBox(height: 10),
            const AppSkeleton(width: double.infinity),
          ],
        ),
      ),
    );
  }
}
