import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/date_text.dart';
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

  /// Notifications in a row that share a day, newest first as the API sends them.
  static List<({String title, List<NotificationItem> items})> _byDay(List<NotificationItem> items) {
    final groups = <({String title, List<NotificationItem> items})>[];

    for (final item in items) {
      final time = item.publishedAt;
      final title = time == null ? 'Lainnya'.tr : DateText.nearDay(time);

      if (groups.isNotEmpty && groups.last.title == title) {
        groups.last.items.add(item);
      } else {
        groups.add((title: title, items: [item]));
      }
    }

    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      statusBar: SystemUiOverlayStyle.dark,
      backdrop: const ColoredBox(color: AppColors.background),
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: AppPageBar(
        title: 'Notifikasi'.tr,
        color: AppColors.foreground,
        buttonColor: AppColors.card,
        action: Obx(
          () => controller.list.value != null && controller.hasUnread
              ? AppRoundButton(
                  tooltip: 'Tandai semua dibaca'.tr,
                  background: AppColors.card,
                  onTap: controller.markAllRead,
                  child: const Icon(Icons.done_all_rounded, size: 20, color: AppColors.foreground),
                )
              : const SizedBox(width: 44),
        ),
      ),
      children: [
        Obx(() {
          final list = controller.list.value;
          final error = controller.error.value;

          if (list == null) {
            return error == null
                ? const _Loading()
                : AppPageCard(
                    top: 18,
                    minHeight: 280,
                    child: AppLoadError(message: error, onRetry: controller.load),
                  );
          }

          if (list.items.isEmpty) {
            return AppPageCard(
              top: 18,
              minHeight: 280,
              child: AppEmptyState(
                icon: Iconsax.notification,
                title: 'Belum ada notifikasi'.tr,
                description: 'Kabar dari Readora akan muncul di sini.'.tr,
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final group in _byDay(list.items)) ...[
                _DayTitle(title: group.title),
                AppPageCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (final (index, item) in group.items.indexed)
                        _Tile(item: item, isFirst: index == 0, onTap: () => _open(item)),
                    ],
                  ),
                ),
              ],
              if (controller.isLoadingMore.value) const AppLoadingMore(),
            ],
          );
        }),
      ],
    );
  }
}

class _DayTitle extends StatelessWidget {
  const _DayTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.mutedForeground)),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item, required this.isFirst, required this.onTap});

  final NotificationItem item;
  final bool isFirst;
  final VoidCallback onTap;

  /// The icon and its colors, by what the notification is about.
  static (IconData, Color, Color) _look(NotificationItem item) => switch (item.kind) {
    NotificationKind.announcement when item.bookSlug != null => (Iconsax.book_1, AppColors.accent, AppColors.onAccent),
    NotificationKind.announcement => (Iconsax.notification, AppColors.info, AppColors.onInfo),
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final (icon, background, foreground) = _look(item);

    return Semantics(
      label: item.isRead ? null : 'Belum dibaca'.tr,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: isFirst ? null : const Border(top: BorderSide(color: AppColors.mutedSurface)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: background, borderRadius: AppRadius.mdAll),
                child: Icon(icon, size: 20, color: foreground),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w600),
                    ),
                    if (item.body.isNotEmpty)
                      Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
                    if (item.publishedAt case final time?)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(DateText.time(time), style: muted),
                      ),
                  ],
                ),
              ),
              if (!item.isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Day titles and rows shaped like the list, while the first page loads.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final rows in [2, 3]) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Align(alignment: Alignment.centerLeft, child: AppSkeleton(width: 80, height: 12)),
            ),
            AppPageCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var row = 0; row < rows; row++)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        spacing: 12,
                        children: [
                          AppSkeleton(width: 40, height: 40),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [AppSkeleton(width: 160), AppSkeleton(width: 110, height: 12)],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
