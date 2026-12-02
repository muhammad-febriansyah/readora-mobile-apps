import 'package:get/get.dart' show Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_detail.dart';
import '../../controllers/book_detail_controller.dart';

/// Always in reach: read and listen, or the comment field on its tab.
class DetailBottomBar extends StatelessWidget {
  const DetailBottomBar({super.key, required this.controller, required this.detail});

  final BookDetailController controller;
  final BookDetail detail;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.card,
        boxShadow: [BoxShadow(color: Color(0x14000000), offset: Offset(0, -6), blurRadius: 20)],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Obx(
            () => controller.tab.value == BookTab.comments
                ? _CommentField(controller: controller)
                : _Actions(controller: controller, detail: detail),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.controller, required this.detail});

  final BookDetailController controller;
  final BookDetail detail;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final summary = controller.selectedSummary;

      if (summary == null) {
        final isSaved = controller.isSaved.value;

        return AppButton(
          label: isSaved ? 'Tersimpan'.tr : 'Simpan buku'.tr,
          icon: isSaved ? Iconsax.archive_tick : Iconsax.archive_add,
          variant: isSaved ? AppButtonVariant.outline : AppButtonVariant.primary,
          isExpanded: true,
          onPressed: controller.toggleSaved,
        );
      }

      final read = AppButton(
        label: switch (summary) {
          _ when !detail.canReadFull => 'Baca preview'.tr,
          DetailSummary(isStarted: true) => 'Lanjutkan'.tr,
          DetailSummary(isCompleted: true) => 'Baca lagi'.tr,
          _ => 'Baca @minutes menit'.trParams({'minutes': '${summary.minutes}'}),
        },
        icon: Iconsax.book_1,
        isExpanded: true,
        variant: detail.canReadFull ? AppButtonVariant.primary : AppButtonVariant.outline,
        onPressed: controller.read,
      );
      final second = !detail.canReadFull
          ? AppButton(label: 'Lihat paket'.tr, icon: Iconsax.crown_1, isExpanded: true, onPressed: controller.openPlans)
          : summary.hasAudio
          ? AppButton(
              label: 'Dengar'.tr,
              icon: Iconsax.headphone,
              variant: AppButtonVariant.outline,
              isExpanded: true,
              onPressed: controller.listen,
            )
          : null;

      if (second == null) {
        return read;
      }

      return Row(
        spacing: 12,
        children: [
          Expanded(flex: 4, child: read),
          Expanded(flex: detail.canReadFull ? 3 : 4, child: second),
        ],
      );
    });
  }
}

/// Looks like a field, opens the composer.
class _CommentField extends StatelessWidget {
  const _CommentField({required this.controller});

  final BookDetailController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.canComment) {
        return AppButton(
          label: 'Verifikasi email untuk berkomentar'.tr,
          icon: Iconsax.sms,
          variant: AppButtonVariant.outline,
          isExpanded: true,
          onPressed: controller.openVerifyEmail,
        );
      }

      return Row(
        spacing: 10,
        children: [
          AppRoundButton(
            tooltip: 'Tambah foto'.tr,
            background: AppColors.accent,
            onTap: controller.writeComment,
            child: const Icon(Iconsax.gallery_add, size: 20, color: AppColors.onAccent),
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: 'Tulis komentar'.tr,
              excludeSemantics: true,
              onTap: controller.writeComment,
              child: Material(
                color: AppColors.muted,
                borderRadius: AppRadius.fullAll,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: controller.writeComment,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tulis komentar'.tr,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                          ),
                        ),
                        const Icon(Iconsax.emoji_happy, size: 22, color: AppColors.mutedForeground),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
