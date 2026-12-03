import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/blog.dart';
import '../controllers/blog_controller.dart';
import 'widgets/blog_cover.dart';

/// The latest post large, the others below it.
class BlogView extends GetView<BlogController> {
  const BlogView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppGreenPage(
      greenHeight: 300,
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: Column(
        children: [
          AppPageBar(title: 'Blog'.tr),
          Text(
            'Tips membaca dan kabar Readora'.tr,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.8)),
          ),
        ],
      ),
      children: [
        Obx(() {
          final list = controller.list.value;
          final error = controller.error.value;

          if (list == null) {
            return AppPageCard(
              top: 16,
              minHeight: 320,
              child: error == null ? const _Skeleton() : AppLoadError(message: error, onRetry: controller.load),
            );
          }

          if (list.items.isEmpty) {
            return AppPageCard(
              top: 16,
              minHeight: 280,
              child: AppEmptyState(
                icon: Iconsax.document_text,
                title: 'Belum ada artikel'.tr,
                description: 'Artikel baru akan muncul di sini.'.tr,
              ),
            );
          }

          final [latest, ...others] = list.items;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageCard(
                top: 16,
                padding: EdgeInsets.zero,
                child: _Featured(post: latest, onTap: () => controller.open(latest)),
              ),
              if (others.isNotEmpty)
                AppPageCard(
                  top: 12,
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: AppSectionTitle(title: 'Terbaru'.tr),
                      ),
                      for (final (index, post) in others.indexed)
                        _Row(post: post, isLast: index == others.length - 1, onTap: () => controller.open(post)),
                    ],
                  ),
                ),
              if (controller.isLoadingMore.value) const AppLoadingMore(),
            ],
          );
        }),
      ],
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured({required this.post, required this.onTap});

  final BlogPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final excerpt = post.excerpt;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlogCover(post: post, height: 180),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(post.title, style: text.titleLarge),
                  if (excerpt != null)
                    Text(
                      excerpt,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                    ),
                  const SizedBox(height: 4),
                  Text(blogMeta(post), style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.post, required this.isLast, required this.onTap});

  final BlogPost post;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.mutedSurface)),
          ),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(post.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                    Text(blogMeta(post), style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              BlogCover(post: post, height: 76, width: 76, radius: 14),
            ],
          ),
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
          AppSkeleton(width: double.infinity, height: 180, radius: 16),
          SizedBox(height: 2),
          AppSkeleton(width: 260, height: 22),
          AppSkeleton(width: double.infinity),
          AppSkeleton(width: 140, height: 12),
        ],
      ),
    );
  }
}
