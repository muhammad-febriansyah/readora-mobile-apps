import 'dart:math';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_insets.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final controller = Get.find<OnboardingController>();

  /// Loads every picture first, so none flashes in while swiping.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    for (final step in OnboardingController.steps) {
      precacheImage(AssetImage(step.image), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        canPop: controller.currentStep.value == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            controller.previous();
          }
        },
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        const AppLanguageButton(background: AppColors.card),
                        const Spacer(),
                        Visibility(
                          visible: !controller.isLastStep,
                          child: AppButton(
                            label: 'Lewati'.tr,
                            variant: AppButtonVariant.ghost,
                            onPressed: controller.finish,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: controller.pageController,
                    onPageChanged: (step) => controller.currentStep.value = step,
                    children: [for (final step in OnboardingController.steps) _StepPage(step: step)],
                  ),
                ),
                const SizedBox(height: 16),
                _Dots(count: OnboardingController.steps.length, current: controller.currentStep.value),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppInsets.gutter, 24, AppInsets.gutter, AppInsets.gutter),
                  child: AppButton(
                    label: controller.isLastStep ? 'Mulai membaca'.tr : 'Lanjut'.tr,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onPressed: controller.next,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.step});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // Scrolls when large text leaves too little room.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                step.image,
                semanticLabel: step.imageLabel.tr,
                height: (constraints.maxHeight * 0.62).clamp(160, max(160, min(constraints.maxWidth, 420))).toDouble(),
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(step.title.tr, textAlign: TextAlign.center, style: text.headlineSmall),
              ),
              const SizedBox(height: 12),
              Text(
                step.description.tr,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: AppColors.mutedForeground),
              ),
            ],
          ),
        ),
      ),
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
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          for (var index = 0; index < count; index++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: index == current ? 24 : 8,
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
