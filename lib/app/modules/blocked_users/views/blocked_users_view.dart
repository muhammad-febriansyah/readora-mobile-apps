import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../controllers/blocked_users_controller.dart';

class BlockedUsersView extends GetView<BlockedUsersController> {
  const BlockedUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = Get.find<AppConfig>();

    return AppGreenPage(
      greenHeight: 130,
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AppPageBar(title: 'Pengguna diblokir'.tr),
      ),
      children: [
        AppPagedCard<BlockedUser>(
          controller: controller,
          empty: AppEmptyState(
            icon: Iconsax.user,
            title: 'Tidak ada yang diblokir'.tr,
            description: 'Komentar pengguna yang kamu blokir tidak akan tampil.'.tr,
          ),
          itemBuilder: (user, isLast) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                AppAvatar(name: user.name, imageUrl: config.mediaUrl(user.avatarUrl), size: 42),
                Expanded(
                  child: Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                AppButton(
                  label: 'Buka blokir'.tr,
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.outline,
                  onPressed: () => controller.unblock(user),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
