import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Transition;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/splash_controller.dart';
import 'widgets/splash_shelf.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    // Creates the controller, which starts the countdown.
    controller;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.splash,
        body: Column(
          children: [
            const Expanded(
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: _FadeIn(child: AppLogo(height: 150, maxWidth: 240)),
                  ),
                ),
              ),
            ),
            SplashShelf(label: 'Ringkasan buku dalam 15 menit'.tr),
          ],
        ),
      ),
    );
  }
}

/// Fades and grows its child once. Skipped when the reader turned animations off.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.scale(scale: 0.9 + 0.1 * value, child: child),
      ),
      child: child,
    );
  }
}
