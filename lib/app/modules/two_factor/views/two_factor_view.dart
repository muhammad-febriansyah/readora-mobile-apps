import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../controllers/two_factor_controller.dart';

class TwoFactorView extends GetView<TwoFactorController> {
  const TwoFactorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final usesRecoveryCode = controller.usesRecoveryCode.value;

      return AppAuthLayout(
        title: 'Verifikasi dua langkah'.tr,
        description: usesRecoveryCode
            ? 'Masukkan salah satu kode pemulihan yang kamu simpan'.tr
            : 'Masukkan kode dari aplikasi autentikator kamu'.tr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (usesRecoveryCode)
              AppTextField(
                controller: controller.code,
                label: 'Kode pemulihan'.tr,
                hint: 'Kode pemulihan'.tr,
                isRequired: true,
                isFilled: true,
                errorText: controller.codeError.value,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => controller.submit(),
              )
            else
              AppOtpField(
                controller: controller.code,
                label: 'Kode autentikasi'.tr,
                errorText: controller.codeError.value,
                onCompleted: controller.submit,
              ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Verifikasi'.tr,
              icon: Iconsax.login_1,
              isLoading: controller.isSubmitting.value,
              onPressed: controller.submit,
            ),
            const SizedBox(height: 8),
            AppButton(
              label: usesRecoveryCode ? 'Pakai kode autentikasi'.tr : 'Pakai kode pemulihan'.tr,
              variant: AppButtonVariant.ghost,
              onPressed: controller.toggleRecoveryCode,
            ),
          ],
        ),
      );
    });
  }
}
