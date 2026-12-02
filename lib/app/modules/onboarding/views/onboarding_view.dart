import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/onboarding_controller.dart';
import 'widgets/onboarding_art.dart';

/// A drawing on green above a white sheet, like the sign-in pages. The green,
/// the sheet, the dots, and the button stay put; only the drawing and the
/// words slide between steps.
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  /// The top bar under the status bar.
  static const _barHeight = 56.0;

  /// Room the button takes at the foot of the sheet.
  static final _footer = AppButtonSize.lg.height + 24 + 16;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    final sheetTop = (MediaQuery.sizeOf(context).height * 0.6).clamp(330.0, 560.0);

    return Obx(() {
      final step = controller.currentStep.value;
      final isLastStep = controller.isLastStep;

      return PopScope(
        canPop: step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            controller.previous();
          }
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.card,
            body: Stack(
              children: [
                Positioned(top: 0, left: 0, right: 0, height: sheetTop + AppRadius.xl, child: const AppGreenBackdrop()),
                Positioned(
                  top: sheetTop,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: AppRadius.xlTop),
                  ),
                ),
                PageView(
                  controller: controller.pageController,
                  onPageChanged: (index) => controller.currentStep.value = index,
                  children: [
                    for (final item in OnboardingController.steps)
                      _StepPage(
                        step: item,
                        artTop: insets.top + _barHeight,
                        sheetTop: sheetTop,
                        bottomSpace: insets.bottom + _footer,
                      ),
                  ],
                ),
                Positioned(
                  top: insets.top,
                  left: 8,
                  right: 8,
                  height: _barHeight,
                  child: Row(
                    children: [
                      AppLanguageButton(background: AppColors.onPrimary.withValues(alpha: 0.16)),
                      const Spacer(),
                      Visibility(
                        visible: !isLastStep,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: TextButton(
                          onPressed: controller.finish,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.onPrimary,
                            minimumSize: const Size(64, 48),
                            shape: const StadiumBorder(),
                            textStyle: Theme.of(context).textTheme.labelLarge,
                          ),
                          child: Text('Lewati'.tr),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: sheetTop + 28,
                  left: 24,
                  child: _Dots(count: OnboardingController.steps.length, current: step),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: insets.bottom + 24,
                  child: AppButton(
                    label: isLastStep ? 'Mulai membaca'.tr : 'Lanjut'.tr,
                    icon: isLastStep ? Iconsax.book_1 : null,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onPressed: controller.next,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.step, required this.artTop, required this.sheetTop, required this.bottomSpace});

  final OnboardingStep step;
  final double artTop;
  final double sheetTop;
  final double bottomSpace;

  /// The dots and the gap under them, above the title.
  static const _dotsSpace = 28.0 + 8 + 18;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        SizedBox(
          height: sheetTop,
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, artTop, 0, 24),
            child: OnboardingArtView(art: step.art),
          ),
        ),
        // Scrolls when large text leaves too little room.
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, _dotsSpace, 24, bottomSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    step.title.tr,
                    style: GoogleFonts.poppins(textStyle: text.headlineSmall, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 8),
                Text(step.description.tr, style: text.bodyLarge?.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Langkah @current dari @total'.trParams({'current': '${current + 1}', 'total': '$count'}),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var index = 0; index < count; index++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: index == current ? 26 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: index == current ? AppColors.primary : AppColors.border,
                borderRadius: AppRadius.fullAll,
              ),
            ),
        ],
      ),
    );
  }
}
