import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppGreenPage(
      greenHeight: 130,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AppPageBar(title: 'Ubah kata sandi'.tr),
      ),
      bottomBar: AppBottomBar(
        child: Obx(
          () => AppButton(
            label: 'Simpan kata sandi'.tr,
            icon: Iconsax.lock_1,
            size: AppButtonSize.lg,
            isExpanded: true,
            isLoading: controller.isSubmitting.value,
            onPressed: controller.submit,
          ),
        ),
      ),
      children: [
        AppPageCard(
          child: AutofillGroup(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: controller.currentPassword,
                    label: 'Kata sandi saat ini'.tr,
                    hint: 'Kata sandi saat ini'.tr,
                    isRequired: true,
                    isFilled: true,
                    isPassword: true,
                    errorText: controller.errors['current_password'],
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.password],
                    onChanged: controller.validateOnChange,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    controller: controller.password,
                    label: 'Kata sandi baru'.tr,
                    hint: 'Kata sandi baru'.tr,
                    isRequired: true,
                    isFilled: true,
                    isPassword: true,
                    errorText: controller.errors['password'],
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: controller.validateOnChange,
                  ),
                  const SizedBox(height: 10),
                  AppPasswordRules(controller: controller.password),
                  const SizedBox(height: 18),
                  AppTextField(
                    controller: controller.passwordConfirmation,
                    label: 'Ulangi kata sandi baru'.tr,
                    hint: 'Ketik sekali lagi'.tr,
                    isRequired: true,
                    isFilled: true,
                    isPassword: true,
                    errorText: controller.errors['password_confirmation'],
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: controller.validateOnChange,
                    onSubmitted: (_) => controller.submit(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      const Icon(Iconsax.mobile, size: 18, color: AppColors.mutedForeground),
                      Expanded(
                        child: Text(
                          'Setelah diganti, akunmu otomatis keluar dari perangkat lain.'.tr,
                          style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
