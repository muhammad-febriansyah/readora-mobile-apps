import 'package:flutter/widgets.dart';
import 'package:get/get.dart' show Trans;

/// Form checks shared by every page. They return null when the value is fine.
/// Labels are the Indonesian text and get translated here.
abstract final class Validators {
  static const _minimumPasswordLength = 8;
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? required(String value, String label) => value.trim().isEmpty ? _missing(label) : null;

  static String? email(String value) {
    final missing = required(value, 'Alamat email');

    return missing ?? (_emailPattern.hasMatch(value.trim()) ? null : 'Format email tidak valid.'.tr);
  }

  /// Spaces can be part of a password, so only an empty one counts as missing.
  static String? password(String value, String label, {bool isNew = true}) {
    if (value.isEmpty) {
      return _missing(label);
    }

    return isNew && value.characters.length < _minimumPasswordLength
        ? '@label minimal @count karakter.'.trParams({'label': label.tr, 'count': '$_minimumPasswordLength'})
        : null;
  }

  static String _missing(String label) => '@label wajib diisi.'.trParams({'label': label.tr});

  static String? confirmation(String value, String password) {
    if (value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi.'.tr;
    }

    return value == password ? null : 'Konfirmasi kata sandi tidak sama.'.tr;
  }
}
