import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../../../routes/app_links.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  Future<void> _open(NotificationItem item) async {
    controller.markRead(item);

    final slug = await AppSheet.show<String>(
      title: item.title,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(item.body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
          if (item.bookSlug case final slug?)
            AppButton(
              label: 'Buka buku'.tr,
              icon: Iconsax.book_1,
              size: AppButtonSize.lg,
              onPressed: () => Navigator.of(context).pop(slug),
            ),
        ],
      ),
    );

    if (slug != null) {
      await Get.toNamed<void>(AppLinks.bookDetail(slug));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      greenHeight: 130,
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AppPageBar(title: 'Notifikasi'.tr),
      ),
      children: [
        AppPagedCard<NotificationItem>(
          controller: controller,
          empty: AppEmptyState(
            icon: Iconsax.notification,
            title: 'Belum ada notifikasi'.tr,
            description: 'Kabar dari Readora akan muncul di sini.'.tr,
          ),
          itemBuilder: (item, isLast) => _Tile(item: item, onTap: () => _open(item)),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return Semantics(
      label: item.isRead ? null : 'Belum dibaca'.tr,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: item.isRead ? AppColors.mutedSurface : AppColors.accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Iconsax.notification,
                  size: 20,
                  color: item.isRead ? AppColors.mutedForeground : AppColors.onAccent,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(item.title, style: text.titleSmall),
                    Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
                    if (item.publishedAt case final time?) Text(TimeAgo.of(time), style: muted),
                  ],
                ),
              ),
              if (!item.isRead)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
