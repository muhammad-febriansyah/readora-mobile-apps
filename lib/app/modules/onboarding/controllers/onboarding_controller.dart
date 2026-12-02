import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/app_preferences.dart';
import '../../../routes/app_pages.dart';

/// One onboarding page. The view draws the picture that belongs to [art].
class OnboardingStep {
  const OnboardingStep({required this.art, required this.title, required this.description});

  final OnboardingArt art;
  final String title;
  final String description;
}

enum OnboardingArt { covers, audio, assistant }

class OnboardingController extends GetxController {
  OnboardingController(this._preferences);

  static const steps = [
    OnboardingStep(
      art: OnboardingArt.covers,
      title: 'Inti buku dalam 15 menit',
      description: 'Ringkasan padat dari buku pilihan, ditulis ulang supaya mudah dipahami.',
    ),
    OnboardingStep(
      art: OnboardingArt.audio,
      title: 'Baca atau dengarkan',
      description: 'Putar versi audio saat di jalan, lalu lanjutkan dari bagian terakhir kapan saja.',
    ),
    OnboardingStep(
      art: OnboardingArt.assistant,
      title: 'Tanya Libbi, simpan yang penting',
      description: 'Libbi menjelaskan isi buku. Sorotan dan catatanmu tersimpan rapi di Koleksi.',
    ),
  ];

  final AppPreferences _preferences;
  final pageController = PageController();
  final currentStep = 0.obs;

  bool get isLastStep => currentStep.value == steps.length - 1;

  bool _isFinishing = false;

  void next() => isLastStep ? finish() : _goTo(currentStep.value + 1);

  void previous() => _goTo(currentStep.value - 1);

  Future<void> finish() async {
    if (_isFinishing) {
      return;
    }

    _isFinishing = true;
    await _preferences.finishOnboarding();
    await Get.offAllNamed<void>(Routes.MAIN);
  }

  void _goTo(int step) {
    if (WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations) {
      pageController.jumpToPage(step);

      return;
    }

    pageController.animateToPage(step, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
