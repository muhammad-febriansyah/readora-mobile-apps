import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../routes/app_pages.dart';

/// Shown once the account is gone. The session is already cleared.
class AccountDeletedView extends StatelessWidget {
  const AccountDeletedView({super.key});

  void _restart() => Get.offAllNamed<void>(Routes.LOGIN);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _restart(),
      child: Scaffold(
        body: AppBookPattern(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(color: Color(0x26000000), blurRadius: 50, offset: Offset(0, 24), spreadRadius: -24),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                        child: const Icon(Iconsax.tick_circle, size: 30, color: AppColors.onAccent),
                      ),
                      const SizedBox(height: 18),
                      Semantics(
                        header: true,
                        child: Text(
                          'Akunmu sudah dihapus'.tr,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 23,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Terima kasih sudah membaca bersama Readora. Kamu selalu bisa membuat akun baru.'.tr,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground, height: 1.6),
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Kembali ke awal'.tr,
                        size: AppButtonSize.lg,
                        isExpanded: true,
                        onPressed: _restart,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
