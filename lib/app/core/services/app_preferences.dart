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
  static const _locationAskedKey = 'location_asked';
  static const _locationSentKey = 'location_sent';
  static const _pushAskedKey = 'push_asked';
  static const _pushDeviceKey = 'push_device';
  static const _pushTopicKey = 'push_topic';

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

  /// Whether the reader was already asked for their location. Kept when they
  /// sign out: the question comes once per install.
  bool get isLocationAsked => _store?.getBool(_locationAskedKey) ?? false;

  Future<void> saveLocationAsked() async {
    try {
      await _store?.setBool(_locationAskedKey, true);
    } catch (error) {
      debugPrint('The location question was not saved: $error');
    }
  }

  /// Which reader last sent their place names, and when. Holds no place.
  ({int userId, DateTime sentAt})? get locationSent {
    final saved = _store?.getStringList(_locationSentKey);
    final userId = saved != null && saved.length == 2 ? int.tryParse(saved.first) : null;
    final sentAt = saved != null && saved.length == 2 ? DateTime.tryParse(saved.last) : null;

    return userId == null || sentAt == null ? null : (userId: userId, sentAt: sentAt);
  }

  Future<void> saveLocationSent(int userId, DateTime sentAt) async {
    try {
      await _store?.setStringList(_locationSentKey, ['$userId', sentAt.toIso8601String()]);
    } catch (error) {
      debugPrint('The location time was not saved: $error');
    }
  }

  /// Whether the reader was already asked to allow notifications. Kept when
  /// they sign out: the question comes once per install.
  bool get isPushAsked => _store?.getBool(_pushAskedKey) ?? false;

  Future<void> savePushAsked() async {
    try {
      await _store?.setBool(_pushAskedKey, true);
    } catch (error) {
      debugPrint('The notification question was not saved: $error');
    }
  }

  /// Which reader last registered this phone for push notifications, with
  /// which Firebase token, and when. That token is no secret like the login
  /// token: it only lets the server address this phone.
  ({int userId, String token, DateTime sentAt})? get pushDevice {
    final saved = _store?.getStringList(_pushDeviceKey);
    final userId = saved != null && saved.length == 3 ? int.tryParse(saved[0]) : null;
    final token = saved != null && saved.length == 3 && saved[1].isNotEmpty ? saved[1] : null;
    final sentAt = saved != null && saved.length == 3 ? DateTime.tryParse(saved[2]) : null;

    return userId == null || token == null || sentAt == null ? null : (userId: userId, token: token, sentAt: sentAt);
  }

  /// Null forgets the registration, so the next reader registers again.
  Future<void> savePushDevice(({int userId, String token, DateTime sentAt})? device) async {
    try {
      await (device == null
          ? _store?.remove(_pushDeviceKey)
          : _store?.setStringList(_pushDeviceKey, ['${device.userId}', device.token, device.sentAt.toIso8601String()]));
    } catch (error) {
      debugPrint('The push registration was not saved: $error');
    }
  }

  /// The announcement topic this phone is subscribed to, such as
  /// `announcements-id`. Null when it follows none.
  String? get pushTopic => _store?.getString(_pushTopicKey);

  Future<void> savePushTopic(String? topic) async {
    try {
      await (topic == null ? _store?.remove(_pushTopicKey) : _store?.setString(_pushTopicKey, topic));
    } catch (error) {
      debugPrint('The push topic was not saved: $error');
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
