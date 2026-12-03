import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

class EditProfileController extends GetxController {
  EditProfileController(this.auth, this._repository);

  /// The server takes avatars up to 2 MB.
  static const _maxBytes = 2 * 1024 * 1024;
  static const _avatarSize = 1024.0;

  final AuthService auth;
  final AccountRepository _repository;

  late final name = TextEditingController(text: auth.user.value?.name);
  late final email = TextEditingController(text: auth.user.value?.email);
  late final phone = TextEditingController(text: auth.user.value?.phone);
  late final address = TextEditingController(text: auth.user.value?.address);

  final errors = <String, String>{}.obs;
  final isSaving = false.obs;
  final isChangingAvatar = false.obs;

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    address.dispose();
    super.onClose();
  }

  static String? _orNull(TextEditingController field) => field.text.trim().isEmpty ? null : field.text.trim();

  Future<void> save() async {
    if (isSaving.value) {
      return;
    }

    errors.clear();

    if (name.text.trim().isEmpty) {
      errors['name'] = 'Nama wajib diisi.'.tr;

      return;
    }

    isSaving.value = true;
    final isNewEmail = email.text.trim() != auth.user.value?.email;

    try {
      await _repository.updateProfile(
        name: name.text.trim(),
        email: email.text.trim(),
        phone: _orNull(phone),
        address: _orNull(address),
      );
      await auth.refreshUser();
      AppToast.success('Profil disimpan'.tr, message: isNewEmail ? 'Cek email barumu untuk verifikasi.'.tr : null);
      Get.back<void>();
    } on ApiException catch (exception) {
      if (isClosed) {
        return;
      }

      errors.assignAll(exception.fieldErrors);

      if (exception.fieldErrors.isEmpty) {
        AppToast.error('Profil gagal disimpan'.tr, message: exception.message);
      }
    } finally {
      if (!isClosed) {
        isSaving.value = false;
      }
    }
  }

  Future<void> pickAvatar(ImageSource source) async {
    try {
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: _avatarSize,
        maxHeight: _avatarSize,
        imageQuality: 85,
      );

      if (photo == null) {
        return;
      }

      if (await photo.length() > _maxBytes) {
        AppToast.warning('Ukuran avatar maksimal 2 MB'.tr);

        return;
      }

      await _changeAvatar(() => _repository.updateAvatar(photo.path));
    } on PlatformException catch (error) {
      debugPrint('No photo was picked: ${error.code}');
      AppToast.warning(
        source == ImageSource.camera ? 'Kamera tidak bisa dibuka'.tr : 'Galeri tidak bisa dibuka'.tr,
        message: 'Izinkan aksesnya di pengaturan HP.'.tr,
      );
    }
  }

  Future<void> removeAvatar() => _changeAvatar(_repository.deleteAvatar);

  Future<void> _changeAvatar(Future<void> Function() request) async {
    isChangingAvatar.value = true;

    try {
      await request();
      await auth.refreshUser();
      AppToast.success('Foto profil diperbarui'.tr);
    } on ApiException catch (exception) {
      AppToast.error('Foto gagal diperbarui'.tr, message: exception.fieldErrors['avatar'] ?? exception.message);
    } finally {
      if (!isClosed) {
        isChangingAvatar.value = false;
      }
    }
  }
}
