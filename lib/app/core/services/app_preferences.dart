import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small settings kept on the device. The storage is not encrypted, so the
/// login token must never be saved here.
class AppPreferences extends GetxService {
  AppPreferences(this._store);

  static const _onboardingKey = 'onboarding_done';
  static const _siteSettingsKey = 'site_settings';
  static const _signedInKey = 'signed_in';
  static const _languageKey = 'language';
  static const _readerKey = 'reader_settings';
  static const _searchesKey = 'recent_searches';
  static const _offeredUpdateKey = 'offered_update';

  /// Null when the device storage cannot be read. The app still opens, it only
  /// forgets these settings.
  final SharedPreferences? _store;

  static Future<AppPreferences> load() async {
    try {
      return AppPreferences(await SharedPreferences.getInstance());
    } catch (error) {
      debugPrint('Preferences are unavailable: $error');

      return AppPreferences(null);
    }
  }

  bool get isOnboardingDone => _store?.getBool(_onboardingKey) ?? false;

  /// Whether a reader was signed in. Holds no secret: the token itself is in
  /// `SecureStore`. Null when the storage cannot be read.
  bool? get isSignedIn => _store == null ? null : _store.getBool(_signedInKey) ?? false;

  Future<void> saveSignedIn(bool isSignedIn) async {
    try {
      await _store?.setBool(_signedInKey, isSignedIn);
    } catch (error) {
      debugPrint('The sign in state was not saved: $error');
    }
  }

  /// The last settings from the API, as JSON.
  String? get siteSettings => _store?.getString(_siteSettingsKey);

  Future<void> saveSiteSettings(String json) async {
    try {
      await _store?.setString(_siteSettingsKey, json);
    } catch (error) {
      debugPrint('The site settings were not saved: $error');
    }
  }

  /// The newest version the reader was already told about.
  String? get offeredUpdate => _store?.getString(_offeredUpdateKey);

  Future<void> saveOfferedUpdate(String version) async {
    try {
      await _store?.setString(_offeredUpdateKey, version);
    } catch (error) {
      debugPrint('The offered update was not saved: $error');
    }
  }

  /// The language the reader picked. Null follows the phone.
  String? get language => _store?.getString(_languageKey);

  Future<void> saveLanguage(String? code) async {
    try {
      await (code == null ? _store?.remove(_languageKey) : _store?.setString(_languageKey, code));
    } catch (error) {
      debugPrint('The language was not saved: $error');
    }
  }

  /// How the reader likes to read, as JSON.
  String? get readerSettings => _store?.getString(_readerKey);

  Future<void> saveReaderSettings(String json) async {
    try {
      await _store?.setString(_readerKey, json);
    } catch (error) {
      debugPrint('The reader settings were not saved: $error');
    }
  }

  /// The latest searches on this device, newest first.
  List<String> get recentSearches => _store?.getStringList(_searchesKey) ?? const [];

  Future<void> saveRecentSearches(List<String> searches) async {
    try {
      await _store?.setStringList(_searchesKey, searches);
    } catch (error) {
      debugPrint('The searches were not saved: $error');
    }
  }

  Future<void> finishOnboarding() async {
    try {
      await _store?.setBool(_onboardingKey, true);
    } catch (error) {
      debugPrint('The onboarding state was not saved: $error');
    }
  }
}
