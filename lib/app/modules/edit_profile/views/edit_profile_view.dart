import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/edit_profile_controller.dart';

/// The camera badge on the avatar.
const _gold = Color(0xFFF2C14E);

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
        greenHeight: 210,
        header: AppPageBar(title: 'Edit profil'.tr),
        bottomBar: AppBottomBar(
          child: AppButton(
            label: 'Simpan'.tr,
            icon: Iconsax.tick_circle,
            size: AppButtonSize.lg,
            isExpanded: true,
            isLoading: controller.isSaving.value,
            onPressed: controller.save,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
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
                        child: AppAvatar(name: user?.name ?? '', imageUrl: controller.auth.avatarUrl, size: 96),
                      ),
                      Positioned(
                        right: -2,
                        bottom: 2,
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _gold,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 3),
                          ),
                          child: controller.isChangingAvatar.value
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.foreground),
                                )
                              : const Icon(Iconsax.camera, size: 17, color: AppColors.foreground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppPageCard(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                AppTextField(
                  controller: controller.name,
                  label: 'Nama'.tr,
                  isFilled: true,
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
                  isFilled: true,
                  isRequired: true,
                  errorText: errors['email'],
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                AppTextField(
                  controller: controller.phone,
                  label: 'Nomor telepon (boleh kosong)'.tr,
                  isFilled: true,
                  errorText: errors['phone'],
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                ),
                AppTextField(
                  controller: controller.address,
                  label: 'Alamat (boleh kosong)'.tr,
                  isFilled: true,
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
