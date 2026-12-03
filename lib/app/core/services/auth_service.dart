import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_sign_in/google_sign_in.dart';

import '../../data/models/app_user.dart';
import '../../data/providers/api_exception.dart';
import '../../routes/app_pages.dart';
import '../../routes/auth_guard.dart';
import '../config/app_config.dart';
import '../utils/app_toast.dart';
import 'app_preferences.dart';
import 'secure_store.dart';

/// Who is signed in. Adds the token to every API request and signs out when the
/// server no longer accepts it.
class AuthService extends GetxService {
  AuthService({
    required this._api,
    required this._config,
    required this._preferences,
    this._store = const DeviceSecureStore(),
  }) {
    _api.interceptors.add(InterceptorsWrapper(onRequest: _addToken, onError: _handleError));
  }

  static const _sessionKey = 'session';

  /// Names this install to the server, so it can tell this phone from another
  /// one signed in to the same account. Kept when the reader signs out.
  static const _deviceIdKey = 'device_id';

  final Dio _api;
  final AppConfig _config;
  final AppPreferences _preferences;
  final SecureStore _store;

  final user = Rxn<AppUser>();
  String? _token;

  /// Runs when the reader signs out on this phone, with the session token that
  /// the server still accepts at that moment. Its errors never stop the sign out.
  Future<void> Function(String sessionToken)? onSignOut;

  bool get isSignedIn => user.value != null;

  String? get avatarUrl => _config.mediaUrl(user.value?.avatarUrl);

  /// Reads the saved session. A damaged one is dropped and the reader signs in again.
  Future<void> restore() async {
    try {
      // The iOS Keychain survives an uninstall and shared_preferences does not,
      // so a new install starts signed out.
      if (_preferences.isSignedIn == false) {
        await _store.delete(_sessionKey);

        return;
      }

      final saved = await _store.read(_sessionKey).timeout(const Duration(seconds: 3));

      if (saved == null) {
        return;
      }

      final data = jsonDecode(saved) as Map<String, dynamic>;
      final token = data['token'] as String;
      user.value = AppUser.fromJson(data['user'] as Map<String, dynamic>);
      _token = token;
    } catch (error) {
      debugPrint('The session was not restored: ${error.runtimeType}');
      _token = null;
      user.value = null;
    }
  }

  /// Throws an [ApiException]. Its `fieldErrors` hold `code` when the account
  /// needs a two-factor code.
  Future<AppUser> login({required String email, required String password, String? code, String? recoveryCode}) =>
      _openSession('/auth/login', {
        'email': email,
        'password': password,
        'code': ?code,
        'recovery_code': ?recoveryCode,
      });

  /// Signs in, or creates an account, with a Google account picked on the
  /// phone. Null when the reader closes the account picker. Throws an
  /// [ApiException], or a [GoogleSignInException] when Google fails.
  Future<AppUser?> loginWithGoogle() async {
    final google = GoogleSignIn.instance;

    if (!_isGoogleReady) {
      await google.initialize(serverClientId: _config.googleServerClientId);
      _isGoogleReady = true;
    }

    final String? idToken;

    try {
      idToken = (await google.authenticate()).authentication.idToken;
    } on GoogleSignInException catch (error) {
      debugPrint('Google sign-in failed: ${error.code.name} ${error.description}');

      // Android also reports an app that is not registered with Google (a signing
      // key missing in Firebase, "[16] Account reauth failed") as canceled.
      if (error.code == GoogleSignInExceptionCode.canceled && !_isSetupError(error)) {
        return null;
      }

      rethrow;
    }

    // Readora keeps its own session, and the picker should ask again next time.
    unawaited(google.signOut());

    if (idToken == null) {
      throw const GoogleSignInException(code: GoogleSignInExceptionCode.unknownError, description: 'No ID token.');
    }

    return _openSession('/auth/google', {'id_token': idToken});
  }

  static bool _isSetupError(GoogleSignInException error) {
    final description = error.description ?? '';

    return description.contains('[16]') || description.toLowerCase().contains('reauth');
  }

  /// Only Android has a Google client so far; iOS needs its own client ID.
  bool get canUseGoogle => _config.googleServerClientId != null && defaultTargetPlatform == TargetPlatform.android;

  bool _isGoogleReady = false;

  /// Creates an account and signs in. Throws an [ApiException] whose
  /// `fieldErrors` use the names of the API fields.
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) => _openSession('/auth/register', {
    'name': name,
    'email': email,
    'password': password,
    'password_confirmation': passwordConfirmation,
  });

  /// Emails a link that opens the reset page on the web. The server answers the
  /// same whether or not the account exists.
  Future<void> sendPasswordResetLink(String email) =>
      guardApi(() => _api.post<void>('/auth/forgot-password', data: {'email': email}));

  Future<void> resendVerificationEmail() => guardApi(() => _api.post<void>('/auth/email/verification-notification'));

  /// Keeps this device signed in and signs out every other one.
  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) => guardApi(
    () => _api.put<void>(
      '/me/password',
      data: {'current_password': currentPassword, 'password': password, 'password_confirmation': passwordConfirmation},
    ),
  );

  /// Deletes the account for good, then leaves the pages that need one.
  /// Leaves the routing to the caller, which shows a goodbye first.
  Future<void> deleteAccount(String password) async {
    await guardApi(() => _api.delete<void>('/me', data: {'password': password}));
    await _clearSession();
  }

  /// Signs out on this device at once, also without a connection.
  Future<void> logout() async {
    final token = _token;
    await _endSession();

    if (token == null) {
      return;
    }

    // Before the server ends the session, so these requests are still accepted.
    try {
      await onSignOut?.call(token);
    } catch (error) {
      debugPrint('The sign out cleanup failed: ${error.runtimeType}');
    }

    try {
      await _api.post<void>('/auth/logout', options: Options(headers: {'Authorization': 'Bearer $token'}));
    } on DioException catch (error) {
      debugPrint('The server did not confirm the sign out: ${error.type.name}');
    }
  }

  /// Updates the name, avatar, and membership. Keeps the known values offline.
  Future<void> refreshUser() async {
    try {
      await reloadUser();
    } on ApiException catch (error) {
      debugPrint('The profile was not refreshed: ${error.statusCode}');
    }
  }

  /// Like [refreshUser], but throws an [ApiException] when it fails.
  Future<void> reloadUser() async {
    final token = _token;

    if (token == null) {
      return;
    }

    try {
      final response = await guardApi(() => _api.get<Map<String, dynamic>>('/me'));
      final data = response.data?['data'];

      // The reader may have signed out while the request was running.
      if (_token == token && data is Map<String, dynamic>) {
        user.value = AppUser.fromJson(data);
        await _save(token, data);
      }
    } on ApiException catch (error) {
      // An admin deactivated the account.
      if (error.statusCode == 403 && _token == token) {
        await _endSession();
        AppToast.error('Kamu keluar dari akun'.tr, message: error.message);
      }

      rethrow;
    } on FormatException {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }
  }

  /// Throws an [ApiException] with the code `signed_in_elsewhere` when the
  /// account is signed in on another device.
  Future<AppUser> _openSession(String path, Map<String, String> data) async {
    final deviceId = await _deviceId();
    final response = await guardApi(
      () => _api.post<Map<String, dynamic>>(
        path,
        data: {...data, 'device_name': 'Readora ${defaultTargetPlatform.name}', 'device_id': ?deviceId},
      ),
    );

    return _startSession(response.data);
  }

  /// Made once per install. Null when the storage cannot be used; the server
  /// then treats this phone as a new device.
  Future<String?> _deviceId() async {
    try {
      final saved = await _store.read(_deviceIdKey);

      if (saved != null && saved.isNotEmpty) {
        return saved;
      }

      final random = Random.secure();
      final created = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      await _store.write(_deviceIdKey, created);

      return created;
    } catch (error) {
      debugPrint('The device id is not available: ${error.runtimeType}');

      return null;
    }
  }

  Future<AppUser> _startSession(Map<String, dynamic>? body) async {
    final token = body?['token'];
    final data = body?['user'];

    if (token is! String || token.isEmpty || data is! Map<String, dynamic>) {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }

    final AppUser signedIn;
    try {
      signedIn = AppUser.fromJson(data);
    } on FormatException {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }

    _token = token;
    user.value = signedIn;
    await _save(token, data);

    return signedIn;
  }

  /// Without storage the reader stays signed in until the app closes.
  Future<void> _save(String token, Map<String, dynamic> data) async {
    try {
      await _store.write(_sessionKey, jsonEncode({'token': token, 'user': data}));
      await _preferences.saveSignedIn(true);
    } catch (error) {
      debugPrint('The session was not saved: ${error.runtimeType}');
    }
  }

  /// Clears the session and leaves the pages that need one.
  Future<void> _endSession() async {
    await _clearSession();

    if (Get.key.currentState != null && !AuthGuard.isPublic(Get.currentRoute)) {
      unawaited(Get.offAllNamed<void>(Routes.LOGIN));
    }
  }

  Future<void> _clearSession() async {
    _token = null;
    user.value = null;
    await _preferences.saveSignedIn(false);

    try {
      await _store.delete(_sessionKey);
    } catch (error) {
      debugPrint('The session was not deleted: ${error.runtimeType}');
    }
  }

  /// The token only goes to the API, never to another host.
  void _addToken(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _token;

    if (token != null && options.uri.origin == _config.apiUrl.origin) {
      options.headers.putIfAbsent('Authorization', () => 'Bearer $token');
    }

    handler.next(options);
  }

  Future<void> _handleError(DioException error, ErrorInterceptorHandler handler) async {
    final sentToken = error.requestOptions.headers['Authorization'];

    // Ignore answers to an older token, such as the one from before a new sign in.
    if (error.response?.statusCode == 401 && _token != null && sentToken == 'Bearer $_token') {
      await _endSession();
      AppToast.warning('Sesi kamu berakhir'.tr, message: 'Masuk lagi untuk melanjutkan.'.tr);
    }

    handler.next(error);
  }
}
