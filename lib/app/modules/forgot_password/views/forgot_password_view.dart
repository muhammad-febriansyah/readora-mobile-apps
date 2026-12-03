import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/forgot_password_controller.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sentTo = controller.sentTo.value;

      return AppAuthLayout(
        title: sentTo == null ? 'Lupa kata sandi'.tr : 'Cek email kamu'.tr,
        // The server never tells whether an account exists, so neither does the app.
        description: sentTo == null
            ? 'Masukkan email untuk menerima tautan atur ulang kata sandi'.tr
            : 'Kalau @email terdaftar, tautan atur ulang sudah dikirim dan berlaku 60 menit'.trParams({
                'email': sentTo,
              }),
        child: sentTo == null ? _Form(controller: controller) : _Sent(controller: controller),
      );
    });
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.controller});

  final ForgotPasswordController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: controller.email,
            label: 'Alamat email'.tr,
            hint: 'nama@email.com',
            isRequired: true,
            isFilled: true,
            errorText: controller.emailError.value,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onChanged: controller.validateOnChange,
            onSubmitted: (_) => controller.submit(),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Kirim tautan'.tr,
            icon: Iconsax.sms,
            isLoading: controller.isSubmitting.value,
            onPressed: controller.submit,
          ),
          const SizedBox(height: 16),
          _BackToLogin(controller: controller),
        ],
      ),
    );
  }
}

class _Sent extends StatelessWidget {
  const _Sent({required this.controller});

  final ForgotPasswordController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final seconds = controller.resendTimer.secondsLeft.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppAlert(
            title: 'Belum menerima email?'.tr,
            description: 'Periksa folder spam, atau pastikan alamat emailnya benar.'.tr,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: seconds > 0
                ? 'Kirim ulang dalam @seconds detik'.trParams({'seconds': '$seconds'})
                : 'Kirim ulang'.tr,
            icon: Iconsax.sms,
            isLoading: controller.isSubmitting.value,
            onPressed: seconds > 0 ? null : controller.submit,
          ),
          const SizedBox(height: 8),
          AppButton(label: 'Ganti email'.tr, variant: AppButtonVariant.ghost, onPressed: controller.changeEmail),
          const SizedBox(height: 8),
          _BackToLogin(controller: controller),
        ],
      );
    });
  }
}

class _BackToLogin extends StatelessWidget {
  const _BackToLogin({required this.controller});

  final ForgotPasswordController controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Atau, kembali ke'.tr,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
        ),
        AppTextLink(label: 'halaman masuk'.tr, onTap: controller.openLogin),
      ],
    );
  }
}
