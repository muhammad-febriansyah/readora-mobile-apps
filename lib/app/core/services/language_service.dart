import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'app_preferences.dart';

/// A language of the app and of the book content.
enum AppLanguage {
  indonesian('id', 'Indonesia'),
  english('en', 'English'),
  malay('ms', 'Melayu');

  const AppLanguage(this.code, this.label);

  final String code;

  /// In the language itself, so it never needs a translation.
  final String label;

  static AppLanguage? of(String? code) => switch (code) {
    // Android still reports the old code for Indonesian.
    'id' || 'in' => indonesian,
    'en' => english,
    'ms' || 'zsm' => malay,
    _ => null,
  };
}

/// Follows the language of the phone until the reader picks one.
class LanguageService extends GetxService with WidgetsBindingObserver {
  LanguageService(this._preferences) {
    _choice.value = AppLanguage.of(_preferences.language);
    current = (_choice.value ?? _systemLanguage).obs;
    Get.locale = Locale(current.value.code);
    WidgetsBinding.instance.addObserver(this);
  }

  final AppPreferences _preferences;

  final _choice = Rxn<AppLanguage>();
  late final Rx<AppLanguage> current;

  bool get followsSystem => _choice.value == null;

  /// The first language of the phone the app knows. Readers of any other
  /// language most likely understand English.
  AppLanguage get _systemLanguage =>
      WidgetsBinding.instance.platformDispatcher.locales
          .map((locale) => AppLanguage.of(locale.languageCode))
          .nonNulls
          .firstOrNull ??
      AppLanguage.english;

  /// Null follows the phone again.
  Future<void> choose(AppLanguage? language) async {
    _choice.value = language;
    await _preferences.saveLanguage(language?.code);
    await _apply(language ?? _systemLanguage);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (followsSystem) {
      _apply(_systemLanguage);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> _apply(AppLanguage language) async {
    if (language == current.value) {
      return;
    }

    // Requests that start while the screen is rebuilt already use the new language.
    current.value = language;
    await Get.updateLocale(Locale(language.code));
  }
}
