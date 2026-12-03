import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground);

    return AppAuthLayout(
      title: 'Buat akun baru'.tr,
      description: 'Isi data di bawah untuk membuat akun'.tr,
      child: AutofillGroup(
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: controller.name,
                label: 'Nama'.tr,
                hint: 'Nama lengkap'.tr,
                isRequired: true,
                isFilled: true,
                errorText: controller.errors['name'],
                maxLength: 255,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onChanged: controller.validateOnChange,
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: controller.email,
                label: 'Alamat email'.tr,
                hint: 'nama@email.com',
                isRequired: true,
                isFilled: true,
                errorText: controller.errors['email'],
                maxLength: 255,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onChanged: controller.validateOnChange,
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: controller.password,
                label: 'Kata sandi'.tr,
                hint: 'Kata sandi'.tr,
                isRequired: true,
                isFilled: true,
                isPassword: true,
                errorText: controller.errors['password'],
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: controller.validateOnChange,
              ),
              const SizedBox(height: 12),
              AppPasswordRules(controller: controller.password),
              const SizedBox(height: 20),
              AppTextField(
                controller: controller.passwordConfirmation,
                label: 'Konfirmasi kata sandi'.tr,
                hint: 'Konfirmasi kata sandi'.tr,
                isRequired: true,
                isFilled: true,
                isPassword: true,
                errorText: controller.errors['password_confirmation'],
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: controller.validateOnChange,
                onSubmitted: (_) => controller.submit(),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Buat akun'.tr,
                icon: Iconsax.user_add,
                isLoading: controller.isSubmitting.value,
                onPressed: controller.submit,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Sudah punya akun?'.tr, style: muted),
                  AppTextLink(label: 'Masuk'.tr, onTap: controller.openLogin),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
