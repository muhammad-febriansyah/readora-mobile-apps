import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../data/repositories/account_repository.dart';
import '../../routes/app_pages.dart';
import '../utils/app_toast.dart';
import '../widgets/app_location_sheet.dart';
import 'app_preferences.dart';
import 'auth_service.dart';

/// Learns the reader's kabupaten/kota, provinsi, and negara, with their
/// permission. The phone turns the approximate position into place names, and
/// only those names reach the server. Coordinates are never sent or saved.
class LocationService extends GetxService {
  LocationService({required this._account, required this._auth, required this._preferences});

  static const _refreshEvery = Duration(days: 7);
  static const _timeout = Duration(seconds: 15);

  final AccountRepository _account;
  final AuthService _auth;
  final AppPreferences _preferences;
  bool _isBusy = false;

  /// Called on the home page. Asks once per install, after our own sheet.
  /// Afterwards it never asks again, it only refreshes the place names silently
  /// at most once a week while the permission is granted.
  Future<void> maybeAsk() async {
    if (!_auth.isSignedIn || _isBusy) {
      return;
    }

    _isBusy = true;

    try {
      if (_preferences.isLocationAsked) {
        await _refreshIfDue();
      } else {
        await _ask();
      }
    } catch (error) {
      debugPrint('The location was not updated: ${error.runtimeType}');
    } finally {
      _isBusy = false;
    }
  }

  /// Only on the home page with nothing on top of it, such as the update sheet.
  /// Otherwise it waits for the next time the home page opens.
  /// `Get.routing.route` is not tracked in this app, so the navigator's own stack
  /// tells: the home page is alone when nothing can be popped.
  bool get _isHomeInFront => Get.currentRoute == Routes.MAIN && !(Get.key.currentState?.canPop() ?? true);

  Future<void> _ask() async {
    if (!_isHomeInFront) {
      return;
    }

    await _preferences.saveLocationAsked();

    if (await AppLocationSheet.show() != true || !await _requestPermission()) {
      return;
    }

    await _send();
  }

  Future<void> _refreshIfDue() async {
    final userId = _auth.user.value?.id;
    final sent = _preferences.locationSent;

    if (userId == null ||
        (sent != null && sent.userId == userId && DateTime.now().difference(sent.sentAt) < _refreshEvery)) {
      return;
    }

    if (_isGranted(await Geolocator.checkPermission())) {
      await _send();
    }
  }

  /// The phone only shows its own question when it was never answered.
  Future<bool> _requestPermission() async {
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.deniedForever) {
      AppToast.warning('Akses lokasi belum diizinkan'.tr, message: 'Izinkan aksesnya di pengaturan HP.'.tr);

      return false;
    }

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return _isGranted(permission);
  }

  bool _isGranted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse || permission == LocationPermission.always;

  /// Reads a rough position, names it on the phone, and sends only the names.
  Future<void> _send() async {
    final userId = _auth.user.value?.id;

    if (userId == null) {
      return;
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      debugPrint('The location service is off.');

      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: _timeout),
    );
    final places = await Geocoding(locale: const Locale('id', 'ID'))
        .placemarkFromCoordinates(position.latitude, position.longitude)
        .timeout(_timeout);
    final place = places.firstOrNull;

    if (place == null) {
      return;
    }

    final city = _filled(place.subAdministrativeArea) ?? _filled(place.locality);
    final province = _filled(place.administrativeArea);
    final country = _filled(place.country);
    final code = _filled(place.isoCountryCode)?.toUpperCase();
    final countryCode = code != null && RegExp(r'^[A-Z]{2}$').hasMatch(code) ? code : null;

    // The reader may have signed out or switched accounts in the meantime.
    if ((city == null && province == null && country == null && countryCode == null) ||
        _auth.user.value?.id != userId) {
      return;
    }

    await _account.updateLocation(city: city, province: province, country: country, countryCode: countryCode);
    await _preferences.saveLocationSent(userId, DateTime.now());
  }

  static String? _filled(String? value) {
    final trimmed = value?.trim();

    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
