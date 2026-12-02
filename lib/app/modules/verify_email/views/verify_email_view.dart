import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../controllers/verify_email_controller.dart';

class VerifyEmailView extends GetView<VerifyEmailController> {
  const VerifyEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppAuthLayout(
      title: 'Verifikasi email kamu'.tr,
      description: 'Buka tautan yang kami kirim ke @email'.trParams({'email': controller.email}),
      child: Obx(() {
        final seconds = controller.resendTimer.secondsLeft.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppAlert(
              title: 'Belum menerima email?'.tr,
              description: 'Periksa folder spam, atau kirim ulang tautannya.'.tr,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Saya sudah verifikasi'.tr,
              icon: Iconsax.tick_circle,
              isLoading: controller.isChecking.value,
              onPressed: controller.check,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: seconds > 0
                  ? 'Kirim ulang dalam @seconds detik'.trParams({'seconds': '$seconds'})
                  : 'Kirim ulang'.tr,
              icon: Iconsax.sms,
              variant: AppButtonVariant.outline,
              isLoading: controller.isSending.value,
              onPressed: seconds > 0 ? null : controller.resend,
            ),
            const SizedBox(height: 12),
            AppButton(label: 'Nanti saja'.tr, variant: AppButtonVariant.ghost, onPressed: controller.skip),
          ],
        );
      }),
    );
  }
}
