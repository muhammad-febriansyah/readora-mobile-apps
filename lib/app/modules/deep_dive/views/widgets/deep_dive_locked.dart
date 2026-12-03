import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/deep_dive.dart';
import '../../controllers/deep_dive_controller.dart';

/// Why the Deep Dive is closed, and the one thing that opens it.
class DeepDiveLocked extends StatelessWidget {
  const DeepDiveLocked({super.key, required this.controller, required this.lock});

  final DeepDiveController controller;
  final DeepDiveLock lock;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final white = AppColors.onPrimary;
    final book = controller.book;
    final muted = text.bodyMedium?.copyWith(color: AppColors.mutedForeground);

    final (icon, title, message) = switch (lock) {
      DeepDiveLock.members => (
        Iconsax.crown_1,
        'Deep Dive khusus anggota'.tr,
        'Berlangganan untuk membaca analisis yang lebih dalam dari ringkasannya.'.tr,
      ),
      DeepDiveLock.missing => (
        Iconsax.document_text,
        'Belum tersedia dalam bahasamu'.tr,
        'Deep Dive buku ini belum ditulis dalam bahasa yang kamu pakai.'.tr,
      ),
    };

    return AppGreenPage(
      greenHeight: 380,
      header: AppPageBar(title: 'Deep Dive'.tr),
      bottomBar: lock == DeepDiveLock.members
          ? AppBottomBar(
              child: AppButton(
                label: 'Lihat paket'.tr,
                icon: Iconsax.crown_1,
                size: AppButtonSize.lg,
                isExpanded: true,
                onPressed: controller.openPlans,
              ),
            )
          : null,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              if (book != null) AppCover(title: book.title, url: book.coverUrl, width: 112, radius: 12),
              const SizedBox(height: 16),
              Text(
                book?.title ?? 'Deep Dive'.tr,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(color: white),
              ),
              Text(
                'Lebih dalam dari ringkasannya'.tr,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: white.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ),
        AppPageCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, size: 22, color: AppColors.onAccent),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(title, style: text.titleMedium),
                    Text(message, style: muted),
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
