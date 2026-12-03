import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/flashcard_review_controller.dart';
import 'widgets/flashcard_stack.dart';

/// The due cards on a green page, one at a time.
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primaryDark,
        body: Stack(
          children: [
            const Positioned.fill(child: AppGreenBackdrop()),
            SafeArea(
              minimum: const EdgeInsets.only(bottom: 14),
              child: Obx(() {
                final cards = controller.cards.value;
                final error = controller.error.value;
                final card = controller.card;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppPageBar(
                      title: card == null ? 'Flashcard'.tr : '',
                      action: card == null
                          ? null
                          : AppRoundButton(
                              tooltip: 'Hapus flashcard'.tr,
                              onTap: controller.delete,
                              child: const Icon(Iconsax.trash, size: 20, color: AppColors.onPrimary),
                            ),
                    ),
                    if (card != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: _Progress(current: controller.index.value + 1, total: cards!.length),
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 34, 20, 20),
                        child: switch ((card, error)) {
                          (final card?, _) => FlashcardStack(
                            card: card,
                            isBackShown: controller.isBackShown.value,
                            onTap: controller.flip,
                          ),
                          (_, final error?) => _StateCard(
                            child: AppLoadError(message: error, onRetry: controller.load),
                          ),
                          _ when cards == null => const Center(
                            child: SizedBox.square(
                              dimension: 26,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onPrimary),
                            ),
                          ),
                          _ => _StateCard(
                            child: AppEmptyState(
                              icon: Iconsax.tick_circle,
                              title: 'Selesai untuk hari ini'.tr,
                              description: 'Kartu berikutnya muncul saat waktunya diulang.'.tr,
                              action: AppButton(label: 'Kembali'.tr, onPressed: Get.back<void>),
                            ),
                          ),
                        },
                      ),
                    ),
                    if (card != null)
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _ratingButtons()),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// Waits for the answer, then for the last rating to be saved.
  Widget _ratingButtons() {
    final isEnabled = controller.isBackShown.value && !controller.isSaving.value;

    return Row(
      spacing: 8,
      children: [
        for (final (rating, label, background, ink) in _ratings)
          Expanded(
            child: TextButton(
              onPressed: isEnabled ? () => controller.rate(rating) : null,
              style: TextButton.styleFrom(
                backgroundColor: background,
                foregroundColor: ink,
                disabledBackgroundColor: AppColors.onPrimary.withValues(alpha: 0.12),
                disabledForegroundColor: AppColors.onPrimary.withValues(alpha: 0.55),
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

class _Progress extends StatelessWidget {
  const _Progress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.fullAll,
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : current / total,
              minHeight: 6,
              backgroundColor: AppColors.onPrimary.withValues(alpha: 0.15),
              color: const Color(0xFFF2C14E),
            ),
          ),
        ),
        Text(
          '@current dari @total'.trParams({'current': '$current', 'total': '$total'}),
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.onPrimary),
        ),
      ],
    );
  }
}

/// A white card for loading problems and the end of the cards.
class _StateCard extends StatelessWidget {
  const _StateCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: Material(color: AppColors.card, borderRadius: BorderRadius.circular(26), child: child),
        ),
      ),
    );
  }
}
