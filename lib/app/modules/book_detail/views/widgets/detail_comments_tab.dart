import 'package:get/get.dart' show Get, Inst, Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_comment.dart';
import '../../controllers/book_detail_controller.dart';
import 'comment_media.dart';
import 'comment_photo_viewer.dart';

const _gutter = 20.0;

class DetailCommentsTab extends StatelessWidget {
  const DetailCommentsTab({super.key, required this.controller});

  final BookDetailController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final comments = controller.comments;
      final error = controller.commentsError.value;
      final isLoading = controller.areCommentsLoading.value;

      if (error != null && comments.isEmpty) {
        return AppEmptyState(
          icon: Iconsax.message,
          title: 'Komentar gagal dimuat'.tr,
          description: error,
          action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: controller.loadComments),
        );
      }

      if (isLoading && comments.isEmpty) {
        return Semantics(
          label: 'Memuat komentar'.tr,
          child: const Column(children: [_CommentSkeleton(), _CommentSkeleton(), _CommentSkeleton()]),
        );
      }

      if (comments.isEmpty) {
        return AppEmptyState(
          icon: Iconsax.message,
          title: 'Belum ada komentar'.tr,
          description: 'Jadilah yang pertama berkomentar.'.tr,
        );
      }

      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            for (final comment in comments)
              _CommentTile(key: ValueKey(comment.id), comment: comment, controller: controller),
            if (isLoading) const _CommentSkeleton(),
          ],
        ),
      );
    });
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({super.key, required this.comment, required this.controller});

  final BookComment comment;
  final BookDetailController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final createdAt = comment.createdAt;

    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 14, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          AppAvatar(
            name: comment.authorName,
            imageUrl: Get.find<AppConfig>().mediaUrl(comment.authorAvatarUrl),
            size: 40,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(comment.authorName, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                if (createdAt != null)
                  Text(TimeAgo.of(createdAt), style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                const SizedBox(height: 6),
                if (comment.body.isNotEmpty) Text(comment.body, style: text.bodyMedium?.copyWith(height: 1.5)),
                if (comment.photos.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  CommentPhotos(
                    photos: comment.photos,
                    onOpen: (index) => CommentPhotoViewer.open(controller, comment, index),
                  ),
                ],
                const SizedBox(height: 10),
                CommentReactions(comment: comment, onReact: (type) => controller.react(comment, type)),
              ],
            ),
          ),
          IconButton(
            onPressed: _openMenu,
            tooltip: 'Pilihan komentar'.tr,
            iconSize: 18,
            color: AppColors.mutedForeground,
            icon: const Icon(Iconsax.more),
          ),
        ],
      ),
    );
  }

  Future<void> _openMenu() async {
    final action = await AppSheet.show<VoidCallback>(
      title: 'Pilihan komentar'.tr,
      builder: (context) => Column(
        children: [
          if (comment.isMine)
            AppMenuTile(
              icon: Iconsax.trash,
              label: 'Hapus komentar'.tr,
              isDestructive: true,
              onTap: () => Navigator.of(context).pop(() => controller.deleteComment(comment)),
            )
          else ...[
            AppMenuTile(
              icon: Iconsax.flag,
              label: 'Laporkan komentar'.tr,
              onTap: () => Navigator.of(context).pop(() => CommentReportSheet.show(controller, comment)),
            ),
            AppMenuTile(
              icon: Iconsax.user_remove,
              label: 'Blokir pengguna'.tr,
              isDestructive: true,
              onTap: () => Navigator.of(context).pop(() => controller.blockAuthor(comment)),
            ),
          ],
        ],
      ),
    );

    action?.call();
  }
}

class _CommentSkeleton extends StatelessWidget {
  const _CommentSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(_gutter, 20, _gutter, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          AppSkeleton(width: 40, height: 40, radius: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                AppSkeleton(width: 120, height: 14),
                AppSkeleton(width: double.infinity, height: 12),
                AppSkeleton(width: 180, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
