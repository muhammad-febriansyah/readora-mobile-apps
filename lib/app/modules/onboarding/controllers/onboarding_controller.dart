import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/app_preferences.dart';
import '../../../routes/app_pages.dart';

class OnboardingStep {
  const OnboardingStep({required this.image, required this.imageLabel, required this.title, required this.description});

  final String image;

  final String imageLabel;
  final String title;
  final String description;
}

class OnboardingController extends GetxController {
  OnboardingController(this._preferences);

  static const steps = [
    OnboardingStep(
      image: 'assets/images/onboarding_1.webp',
      imageLabel: 'Seseorang berpikir: bingung mau baca apa?',
      title: 'Banyak buku, sedikit waktu?',
      description: 'Ringkasan singkat membantumu tahu buku mana yang cocok sebelum mulai membaca.',
    ),
    OnboardingStep(
      image: 'assets/images/onboarding_2.webp',
      imageLabel: 'Seseorang menemukan buku lewat ponsel',
      title: 'Temukan ringkasan yang pas',
      description: 'Cari lewat topik atau penulis, lalu pilih durasi yang sesuai dengan waktumu.',
    ),
    OnboardingStep(
      image: 'assets/images/onboarding_3.webp',
      imageLabel: 'Seseorang membaca buku dengan santai',
      title: 'Baca atau dengarkan',
      description: 'Simpan buku, lanjutkan bacaan terakhir, dan jaga kebiasaan membacamu setiap hari.',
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
