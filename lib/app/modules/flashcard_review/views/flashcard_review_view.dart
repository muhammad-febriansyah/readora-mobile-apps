import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/annotation.dart';
import '../controllers/flashcard_review_controller.dart';

class FlashcardReviewView extends GetView<FlashcardReviewController> {
  const FlashcardReviewView({super.key});

  static const _ratings = [
    (0, 'Lupa', AppColors.error, AppColors.onError),
    (1, 'Sulit', AppColors.warning, AppColors.onWarning),
    (2, 'Ingat', AppColors.success, AppColors.onSuccess),
    (3, 'Mudah', AppColors.info, AppColors.onInfo),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cards = controller.cards.value;
      final error = controller.error.value;
      final card = controller.card;

      return AppGreenPage(
        greenHeight: 190,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: AppPageBar(
            title: card == null
                ? 'Flashcard'.tr
                : '@current dari @total'.trParams({
                    'current': '${controller.index.value + 1}',
                    'total': '${cards!.length}',
                  }),
            action: card == null
                ? null
                : AppRoundButton(
                    tooltip: 'Hapus flashcard'.tr,
                    onTap: controller.delete,
                    child: const Icon(Iconsax.trash, size: 20, color: AppColors.onPrimary),
                  ),
          ),
        ),
        bottomBar: card == null
            ? null
            : AppBottomBar(
                child: controller.isBackShown.value
                    ? _ratingButtons()
                    : AppButton(
                        label: 'Lihat jawaban'.tr,
                        size: AppButtonSize.lg,
                        isExpanded: true,
                        onPressed: controller.flip,
                      ),
              ),
        children: [
          switch ((card, error)) {
            (final card?, _) => _Card(card: card, isBackShown: controller.isBackShown.value, onTap: controller.flip),
            (_, final error?) => AppPageCard(
              child: AppLoadError(message: error, onRetry: controller.load),
            ),
            _ when cards == null => const AppPageCard(minHeight: 320, child: AppLoadingMore()),
            _ => AppPageCard(
              minHeight: 320,
              child: AppEmptyState(
                icon: Iconsax.tick_circle,
                title: 'Selesai untuk hari ini'.tr,
                description: 'Kartu berikutnya muncul saat waktunya diulang.'.tr,
                action: AppButton(label: 'Kembali'.tr, onPressed: Get.back<void>),
              ),
            ),
          },
        ],
      );
    });
  }

  Widget _ratingButtons() {
    return Row(
      spacing: 8,
      children: [
        for (final (rating, label, background, ink) in _ratings)
          Expanded(
            child: TextButton(
              onPressed: controller.isSaving.value ? null : () => controller.rate(rating),
              style: TextButton.styleFrom(
                backgroundColor: background,
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: FittedBox(
                child: Text(label.tr, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.card, required this.isBackShown, required this.onTap});

  final Flashcard card;
  final bool isBackShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppPageCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 340),
          padding: const EdgeInsets.all(26),
          alignment: Alignment.center,
          child: Semantics(
            liveRegion: true,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: [
                AppBadge(label: isBackShown ? 'Jawaban'.tr : 'Pertanyaan'.tr),
                Text(
                  isBackShown ? card.back : card.front,
                  textAlign: TextAlign.center,
                  style: isBackShown ? text.bodyLarge?.copyWith(height: 1.6) : text.titleLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
