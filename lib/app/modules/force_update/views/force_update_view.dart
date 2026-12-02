import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/force_update_controller.dart';

/// Libbi asks the reader to update. There is no way back to the app.
class ForceUpdateView extends GetView<ForceUpdateController> {
  const ForceUpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final latest = controller.updates.latestVersion;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 560,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.accent, AppColors.background],
                  ),
                ),
                child: AppBookPattern(
                  color: Colors.transparent,
                  patternColor: Color(0x12016040),
                  child: SizedBox.expand(),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(30, 24, 30, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Bubble(
                          text: 'Aku sudah pindah ke versi baru. Ikut perbarui, ya, supaya kita bisa lanjut ngobrol soal buku.'
                              .tr,
                        ),
                        const SizedBox(height: 26),
                        const AppLibbi(size: 112),
                        const SizedBox(height: 28),
                        Semantics(
                          header: true,
                          child: Text(
                            'Saatnya memperbarui Readora'.tr,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 25,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: AppColors.foreground,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          latest == null
                              ? 'Versi @installed sudah tidak didukung.'.trParams({
                                  'installed': controller.updates.installedVersion,
                                })
                              : 'Versi @installed sudah tidak didukung. Versi terbaru @latest.'.trParams({
                                  'installed': controller.updates.installedVersion,
                                  'latest': latest,
                                }),
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: AppButton(
            label: controller.isIos ? 'Perbarui di App Store'.tr : 'Perbarui di Play Store'.tr,
            icon: Iconsax.import_1,
            size: AppButtonSize.lg,
            isExpanded: true,
            onPressed: controller.updates.openStore,
          ),
        ),
      ),
    );
  }
}

/// A speech bubble pointing down at Libbi.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const shadow = [BoxShadow(color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -16)];

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          bottom: -8,
          child: Transform.rotate(
            angle: 0.785398,
            child: const SizedBox.square(
              dimension: 18,
              child: DecoratedBox(decoration: BoxDecoration(color: AppColors.card)),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), boxShadow: shadow),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
          ),
        ),
      ],
    );
  }
}
