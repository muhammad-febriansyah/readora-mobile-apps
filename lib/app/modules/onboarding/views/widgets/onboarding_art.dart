import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/app_cover_fan.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../controllers/onboarding_controller.dart';

/// The picture on the green part of an onboarding page. Drawn, not an image,
/// so it shows real covers from the catalog and reads in every language.
class OnboardingArtView extends StatelessWidget {
  const OnboardingArtView({super.key, required this.art});

  final OnboardingArt art;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: switch (art) {
        OnboardingArt.covers => const _CoversArt(),
        OnboardingArt.audio => const _Fitted(child: _AudioArt()),
        OnboardingArt.assistant => const _Fitted(child: _AssistantArt()),
      },
    );
  }
}

/// Shrinks a picture drawn at 350 by 330 dp to fit small phones.
class _Fitted extends StatelessWidget {
  const _Fitted({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: 350, height: 330, child: child),
      ),
    );
  }
}

class _CoversArt extends StatelessWidget {
  const _CoversArt();

  @override
  Widget build(BuildContext context) {
    // The compact fan is about 230 dp tall on a 402 dp wide screen; the
    // chips sit right under it, and the pair is centered in the green.
    return LayoutBuilder(
      builder: (context, constraints) {
        final fanHeight = math.min(constraints.maxHeight - 64, 236 * constraints.maxWidth / 402);

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: math.max(0, fanHeight), child: const AppCoverFan(isCompact: true)),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  _Chip(icon: Iconsax.clock, label: '15 menit baca'.tr),
                  _Chip(icon: Iconsax.lamp_on, label: 'Ide utama'.tr),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AudioArt extends StatelessWidget {
  const _AudioArt();

  static const _bars = [10, 18, 26, 14, 30, 22, 12, 28, 34, 20, 14, 26, 18, 30, 12, 22, 16, 26, 14, 20, 28, 12, 18, 24];

  /// How many bars count as played.
  static const _played = 15;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return FutureBuilder<List<BookItem>>(
      future: AppCoverFan.popularBooks(),
      builder: (context, snapshot) {
        final book = snapshot.data?.firstOrNull;

        return Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Transform.rotate(
                angle: -4 * math.pi / 180,
                child: _Shadowed(
                  radius: 14,
                  child: AppCover(
                    title: book?.title ?? '',
                    url: book?.coverUrl,
                    width: 150,
                    radius: 14,
                    color: const Color(0xFF3F9271),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        AppCover(
                          title: book?.title ?? '',
                          url: book?.coverUrl,
                          width: 38,
                          radius: 6,
                          color: const Color(0xFF3F9271),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dengarkan ringkasan'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall,
                              ),
                              Text(
                                'Lanjut dari bagian terakhir'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          child: SizedBox.square(
                            dimension: 46,
                            child: Icon(Iconsax.pause, color: AppColors.onPrimary, size: 22),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 34,
                      child: Row(
                        spacing: 3,
                        children: [
                          for (final (index, height) in _bars.indexed)
                            Container(
                              width: 4,
                              height: height.toDouble(),
                              decoration: BoxDecoration(
                                color: index < _played ? AppColors.primary : AppColors.border,
                                borderRadius: AppRadius.fullAll,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AssistantArt extends StatelessWidget {
  const _AssistantArt();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const white = AppColors.onPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 36),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: white.withValues(alpha: 0.12),
              border: Border.all(color: white.withValues(alpha: 0.18)),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(6),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    '“Kebiasaan kecil yang diulang setiap hari membawa perubahan besar.”'.tr,
                    style: text.bodyMedium?.copyWith(color: white),
                  ),
                  Row(
                    spacing: 6,
                    children: [
                      Icon(Iconsax.note_2, size: 14, color: white.withValues(alpha: 0.7)),
                      Text(
                        'Disimpan ke sorotan'.tr,
                        style: text.labelSmall?.copyWith(color: white.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerRight,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(6),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Text(
                'Apa maksudnya?'.tr,
                style: text.bodyMedium?.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            const AppLibbi(size: 38, background: AppColors.onPrimary, color: AppColors.primary),
            Flexible(
              child: _Card(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                radius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(6),
                ),
                child: Text(
                  'Mulai dari langkah kecil, misalnya membaca satu halaman setiap pagi.'.tr,
                  style: text.bodyMedium,
                ),
              ),
            ),
            const SizedBox(width: 24),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return _Card(
      radius: AppRadius.fullAll,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

/// A white surface with a soft shadow, for cards and chips over the green.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16), this.radius});

  final Widget child;
  final EdgeInsets padding;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    return _Shadowed(
      radius: 22,
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.card, borderRadius: radius ?? BorderRadius.circular(22)),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _Shadowed extends StatelessWidget {
  const _Shadowed({required this.child, required this.radius, this.borderRadius});

  final Widget child;
  final double radius;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x80000000), blurRadius: 34, offset: Offset(0, 18), spreadRadius: -16),
        ],
      ),
      child: child,
    );
  }
}
