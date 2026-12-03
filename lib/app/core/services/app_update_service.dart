import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:get/get.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/site_settings.dart';
import '../../routes/app_pages.dart';
import '../utils/app_toast.dart';
import '../utils/app_version.dart';
import '../widgets/app_update_sheet.dart';
import 'app_preferences.dart';
import 'site_service.dart';

enum UpdateNeed { none, available, required }

/// Compares the installed version with what the admin panel allows. A version
/// below the minimum can only open the update page.
class AppUpdateService extends GetxService {
  AppUpdateService({
    required this.installedVersion,
    required this.packageName,
    required this._site,
    required this._preferences,
  });

  static Future<AppUpdateService> start({required SiteService site, required AppPreferences preferences}) async {
    final info = await PackageInfo.fromPlatform();

    return AppUpdateService(
      installedVersion: info.version,
      packageName: info.packageName,
      site: site,
      preferences: preferences,
    );
  }

  final String installedVersion;
  final String packageName;
  final SiteService _site;
  final AppPreferences _preferences;
  Worker? _worker;
  bool _isOffering = false;

  AppRelease? get _release => Platform.isIOS
      ? _site.settings.value.ios
      : Platform.isAndroid
      ? _site.settings.value.android
      : null;

  String? get latestVersion => _release?.latestVersion;

  UpdateNeed get need {
    final release = _release;

    if (release == null) {
      return UpdateNeed.none;
    }

    if (AppVersion.isOlder(installedVersion, release.minimumVersion)) {
      return UpdateNeed.required;
    }

    final latest = release.latestVersion;

    return latest != null && AppVersion.isOlder(installedVersion, latest) ? UpdateNeed.available : UpdateNeed.none;
  }

  /// Play Store can be found by the package name; App Store needs the link.
  Uri? get storeUri {
    final url = _release?.storeUrl;

    if (url != null) {
      return Uri.tryParse(url);
    }

    return Platform.isAndroid ? Uri.https('play.google.com', '/store/apps/details', {'id': packageName}) : null;
  }

  @override
  void onInit() {
    super.onInit();
    _worker = ever(_site.settings, (_) => check());
  }

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }

  /// The splash screen decides for itself where to go.
  void check() {
    final route = Get.currentRoute;

    if (route == Routes.SPLASH || route.isEmpty) {
      return;
    }

    if (need == UpdateNeed.required) {
      if (route != Routes.FORCE_UPDATE) {
        Get.offAllNamed<void>(Routes.FORCE_UPDATE);
      }
    } else if (route == Routes.MAIN) {
      unawaited(offerUpdate());
    }
  }

  /// Once per version, on the home page. Android learns about a newer version
  /// from Google Play, iOS from the admin panel.
  Future<void> offerUpdate() async {
    if (_isOffering) {
      return;
    }

    _isOffering = true;

    try {
      final offer = Platform.isAndroid ? await _offerFromPlay() : _offerFromServer();

      if (offer == null || _preferences.offeredUpdate == offer.key) {
        return;
      }

      await _preferences.saveOfferedUpdate(offer.key);

      if (await AppUpdateSheet.show(offer.version) ?? false) {
        await update();
      }
    } finally {
      _isOffering = false;
    }
  }

  ({String key, String? version})? _offerFromServer() {
    final latest = latestVersion;

    return need == UpdateNeed.available && latest != null ? (key: latest, version: latest) : null;
  }

  /// Play only knows the version code, so the sheet shows no version name.
  Future<({String key, String? version})?> _offerFromPlay() async {
    if (need == UpdateNeed.required) {
      return null;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();

      return info.updateAvailability == UpdateAvailability.updateAvailable && info.immediateUpdateAllowed
          ? (key: 'play-${info.availableVersionCode}', version: null)
          : null;
    } on PlatformException catch (_) {
      return null;
    }
  }

  /// On Android, Google Play installs the new version inside the app. When Play
  /// cannot (an APK installed by hand, or no Play account), the store opens.
  Future<void> update() async {
    if (!await updateThroughPlay()) {
      await openStore();
    }
  }

  /// Whether Google Play took over: either it updated the app, or the reader
  /// closed its screen.
  Future<bool> updateThroughPlay() async {
    if (!Platform.isAndroid) {
      return false;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();
      final isWaiting = switch (info.updateAvailability) {
        UpdateAvailability.updateAvailable || UpdateAvailability.developerTriggeredUpdateInProgress => true,
        _ => false,
      };

      if (!isWaiting || !info.immediateUpdateAllowed) {
        return false;
      }

      return await InAppUpdate.performImmediateUpdate() != AppUpdateResult.inAppUpdateFailed;
    } on PlatformException catch (_) {
      return false;
    }
  }

  Future<void> openStore() async {
    final uri = storeUri;
    var isOpened = false;

    try {
      isOpened = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception catch (_) {
      isOpened = false;
    }

    if (!isOpened) {
      AppToast.error(
        'Toko aplikasi tidak bisa dibuka'.tr,
        message: Platform.isIOS ? 'Cari Readora di App Store.'.tr : 'Cari Readora di Play Store.'.tr,
      );
    }
  }
}
