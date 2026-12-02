import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  Future<void> _openAvatarMenu() async {
    final action = await AppSheet.show<VoidCallback>(
      title: 'Foto profil'.tr,
      builder: (context) {
        AppMenuTile tile(IconData icon, String label, VoidCallback action, {bool isDestructive = false}) => AppMenuTile(
          icon: icon,
          label: label,
          isDestructive: isDestructive,
          onTap: () => Navigator.of(context).pop(action),
        );

        return Column(
          children: [
            tile(Iconsax.gallery, 'Galeri'.tr, () => controller.pickAvatar(ImageSource.gallery)),
            tile(Iconsax.camera, 'Kamera'.tr, () => controller.pickAvatar(ImageSource.camera)),
            if (controller.auth.avatarUrl != null)
              tile(Iconsax.trash, 'Hapus foto'.tr, controller.removeAvatar, isDestructive: true),
          ],
        );
      },
    );

    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.auth.user.value;
      final errors = controller.errors;

      return AppGreenPage(
        greenHeight: 200,
        header: AppPageBar(title: 'Edit profil'.tr),
        bottomBar: AppBottomBar(
          child: AppButton(
            label: 'Simpan'.tr,
            size: AppButtonSize.lg,
            isExpanded: true,
            isLoading: controller.isSaving.value,
            onPressed: controller.save,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Semantics(
                button: true,
                label: 'Ubah foto profil'.tr,
                excludeSemantics: true,
                onTap: _openAvatarMenu,
                child: GestureDetector(
                  onTap: controller.isChangingAvatar.value ? null : _openAvatarMenu,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.card, width: 4),
                        ),
                        child: AppAvatar(name: user?.name ?? '', imageUrl: controller.auth.avatarUrl, size: 92),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: AppColors.card, shape: BoxShape.circle),
                          child: controller.isChangingAvatar.value
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                )
                              : const Icon(Iconsax.camera, size: 18, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppPageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                AppTextField(
                  controller: controller.name,
                  label: 'Nama'.tr,
                  isRequired: true,
                  errorText: errors['name'],
                  maxLength: 255,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                ),
                AppTextField(
                  controller: controller.email,
                  label: 'Email'.tr,
                  isRequired: true,
                  errorText: errors['email'],
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                AppTextField(
                  controller: controller.phone,
                  label: 'Nomor telepon (boleh kosong)'.tr,
                  errorText: errors['phone'],
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                ),
                AppTextField(
                  controller: controller.address,
                  label: 'Alamat (boleh kosong)'.tr,
                  errorText: errors['address'],
                  maxLines: 3,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
