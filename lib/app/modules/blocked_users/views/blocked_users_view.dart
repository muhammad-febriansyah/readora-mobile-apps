import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../controllers/blocked_users_controller.dart';

class BlockedUsersView extends GetView<BlockedUsersController> {
  const BlockedUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = Get.find<AppConfig>();

    return AppGreenPage(
      statusBar: SystemUiOverlayStyle.dark,
      backdrop: const ColoredBox(color: AppColors.background),
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: AppPageBar(title: 'Pengguna diblokir'.tr, color: AppColors.foreground, buttonColor: AppColors.card),
      children: [
        Obx(() {
          final list = controller.list.value;
          final error = controller.error.value;

          if (list == null && error != null) {
            return AppPageCard(
              top: 16,
              minHeight: 280,
              child: AppLoadError(message: error, onRetry: controller.load),
            );
          }

          if (list != null && list.items.isEmpty) {
            return AppPageCard(
              top: 16,
              minHeight: 280,
              child: AppEmptyState(
                icon: Iconsax.user,
                title: 'Tidak ada yang diblokir'.tr,
                description: 'Komentar pengguna yang kamu blokir tidak akan tampil.'.tr,
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Note(),
              AppPageCard(
                top: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: list == null
                    ? const _Loading()
                    : Column(
                        children: [
                          for (final (index, user) in list.items.indexed)
                            _Row(
                              user: user,
                              avatarUrl: config.mediaUrl(user.avatarUrl),
                              isFirst: index == 0,
                              onUnblock: () => controller.unblock(user),
                            ),
                          if (controller.isLoadingMore.value) const AppLoadingMore(),
                        ],
                      ),
              ),
            ],
          );
        }),
      ],
    );
  }
}

/// What blocking does, above the list.
class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: AppColors.info, borderRadius: AppRadius.lgAll),
        child: Row(
          spacing: 10,
          children: [
            const Icon(Iconsax.eye_slash, size: 18, color: AppColors.onInfo),
            Expanded(
              child: Text(
                'Komentar pengguna yang kamu blokir tidak akan tampil.'.tr,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onInfo),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.user, required this.avatarUrl, required this.isFirst, required this.onUnblock});

  final BlockedUser user;
  final String? avatarUrl;
  final bool isFirst;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final blockedAt = user.blockedAt;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isFirst ? null : const Border(top: BorderSide(color: AppColors.mutedSurface)),
      ),
      child: Row(
        spacing: 12,
        children: [
          AppAvatar(name: user.name, imageUrl: avatarUrl, size: 42),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                if (blockedAt != null)
                  Text(
                    'Diblokir @time'.trParams({'time': TimeAgo.of(blockedAt)}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
              ],
            ),
          ),
          AppButton(
            label: 'Buka blokir'.tr,
            size: AppButtonSize.sm,
            variant: AppButtonVariant.outline,
            onPressed: onUnblock,
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat'.tr,
      child: Column(
        children: [
          for (var row = 0; row < 4; row++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                spacing: 12,
                children: [
                  AppSkeleton(width: 42, height: 42, radius: 21),
                  Expanded(
                    child: Align(alignment: Alignment.centerLeft, child: AppSkeleton(width: 140)),
                  ),
                  AppSkeleton(width: 96, height: 36, radius: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
