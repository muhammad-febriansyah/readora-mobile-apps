import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground);

    return AppAuthLayout(
      title: 'Masuk ke akun kamu'.tr,
      description: 'Masukkan email dan kata sandi untuk melanjutkan'.tr,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => AppTextField(
                controller: controller.email,
                label: 'Alamat email'.tr,
                hint: 'nama@email.com',
                isRequired: true,
                isFilled: true,
                errorText: controller.emailError.value,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onChanged: controller.validateOnChange,
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => AppTextField(
                controller: controller.password,
                label: 'Kata sandi'.tr,
                hint: 'Kata sandi'.tr,
                isRequired: true,
                isFilled: true,
                isPassword: true,
                errorText: controller.passwordError.value,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onChanged: controller.validateOnChange,
                onSubmitted: (_) => controller.submit(),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppTextLink(label: 'Lupa kata sandi?'.tr, onTap: controller.openForgotPassword),
            ),
            const SizedBox(height: 4),
            Obx(
              () => AppButton(
                label: 'Masuk'.tr,
                icon: Iconsax.login_1,
                isLoading: controller.isSubmitting.value,
                onPressed: controller.submit,
              ),
            ),
            const SizedBox(height: 16),
            const AppDividerLabel(label: 'ATAU'),
            const SizedBox(height: 16),
            Obx(
              () => AppButton(
                label: 'Lanjutkan dengan Google'.tr,
                leading: const GoogleLogo(),
                variant: AppButtonVariant.outline,
                isLoading: controller.isSigningInWithGoogle.value,
                onPressed: controller.signInWithGoogle,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Belum punya akun?'.tr, style: muted),
                AppTextLink(label: 'Daftar'.tr, onTap: controller.openRegister),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
