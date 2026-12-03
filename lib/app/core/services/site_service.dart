import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;

import '../../data/models/site_settings.dart';
import '../config/app_config.dart';
import 'app_preferences.dart';
import 'logo_store.dart';

/// Name, logo, and contact details from the web admin panel.
///
/// The last known values are shown at once and refreshed in the background, so
/// the app opens without waiting for the network.
class SiteService extends GetxService {
  SiteService({
    required this._api,
    required this._config,
    required this._preferences,
    this._logoStore = const LogoStore(),
  }) {
    settings = _fromCache().obs;
  }

  /// The admin panel accepts logos up to 2 MB.
  static const _maxLogoBytes = 3 * 1024 * 1024;

  final Dio _api;
  final AppConfig _config;
  final AppPreferences _preferences;
  final LogoStore _logoStore;

  late final Rx<SiteSettings> settings;

  /// The logo saved on this device. Null until it was downloaded once.
  final logoBytes = Rxn<Uint8List>();

  String? get logoUrl => _config.mediaUrl(settings.value.logoUrl);

  /// Reads the saved logo before the first screen is drawn.
  Future<void> restoreLogo() async {
    final url = settings.value.logoUrl;

    if (url != null) {
      logoBytes.value = await _logoStore.read(url).timeout(const Duration(seconds: 1), onTimeout: () => null);
    }
  }

  /// Keeps the current values when the API cannot be reached.
  Future<void> refreshSettings() async {
    try {
      final response = await _api.get<Map<String, dynamic>>('/settings');
      final data = response.data?['data'];

      if (data is! Map<String, dynamic>) {
        return;
      }

      final previousLogo = settings.value.logoUrl;
      settings.value = SiteSettings.fromJson(data);
      await _preferences.saveSiteSettings(jsonEncode(data));

      if (settings.value.logoUrl != previousLogo) {
        logoBytes.value = null;
      }

      await _syncLogo();
    } catch (error) {
      debugPrint('Site settings were not refreshed: $error');
    }
  }

  Future<void> _syncLogo() async {
    final url = settings.value.logoUrl;

    if (url == null) {
      await _logoStore.clear();

      return;
    }

    if (logoBytes.value != null) {
      return;
    }

    final response = await _api.get<List<int>>(
      _config.mediaUrl(url)!,
      options: Options(responseType: ResponseType.bytes, headers: {'Accept': 'image/*'}),
    );
    final bytes = response.data;
    final isImage = response.headers.value(Headers.contentTypeHeader)?.startsWith('image/') ?? false;

    // An admin may have replaced the logo while it was downloading.
    if (bytes == null || !isImage || bytes.length > _maxLogoBytes || settings.value.logoUrl != url) {
      return;
    }

    logoBytes.value = Uint8List.fromList(bytes);
    await _logoStore.write(url, logoBytes.value!);
  }

  SiteSettings _fromCache() {
    try {
      final data = jsonDecode(_preferences.siteSettings ?? '{}');

      return data is Map<String, dynamic> ? SiteSettings.fromJson(data) : const SiteSettings();
    } on FormatException {
      return const SiteSettings();
    }
  }
}
