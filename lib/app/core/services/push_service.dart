import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/repositories/account_repository.dart';
import '../../routes/app_pages.dart';
import '../utils/app_toast.dart';
import 'app_preferences.dart';
import 'auth_service.dart';
import 'language_service.dart';

/// Push notifications through Firebase Cloud Messaging, only while a reader is
/// signed in. Registers this phone with the server and follows the
/// announcements of the app language. Problems are only logged: push is a
/// bonus, so it never shows an error or holds up the app.
class PushService extends GetxService {
  PushService({required this._account, required this._auth, required this._language, required this._preferences}) {
    _auth.onSignOut = _removeDevice;
  }

  static const _resendEvery = Duration(days: 7);
  static const _startTimeout = Duration(seconds: 10);
  static const _requestTimeout = Duration(seconds: 20);

  final AccountRepository _account;
  final AuthService _auth;
  final LanguageService _language;
  final AppPreferences _preferences;

  Future<void>? _starting;
  bool _isReady = false;

  /// The reader allowed notifications and this phone is registered for them.
  bool _isActive = false;
  bool _isBusy = false;

  /// The last Firebase token the server knows for this phone.
  String? _registeredToken;

  /// The notification that opened the app, handled once the main screen shows.
  RemoteMessage? _initialMessage;

  /// Topic changes run one after another, so the saved topic stays true.
  Future<void> _topicWork = Future.value();

  final _subscriptions = <StreamSubscription<Object?>>[];
  final _workers = <Worker>[];

  /// Only Android has a Firebase config so far. iOS needs its
  /// `GoogleService-Info.plist` and an APNs key first; then this guard goes.
  static bool get _isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static String get _platform => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  /// Connects to Firebase. Called after `runApp`, so a slow or missing
  /// Firebase never delays the app. Without it the service stays off.
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    if (!_isSupported) {
      debugPrint('Push notifications are off: Firebase is not set up for ${defaultTargetPlatform.name} yet.');

      return;
    }

    try {
      await Firebase.initializeApp().timeout(_startTimeout);
      final messaging = FirebaseMessaging.instance;

      _subscriptions.addAll([
        FirebaseMessaging.onMessage.listen(_showInApp),
        FirebaseMessaging.onMessageOpenedApp.listen(_open),
        // ignore: deprecated_member_use, see _register.
        messaging.onTokenRefresh.listen(_onTokenRefresh, onError: _logStreamError),
      ]);
      _workers.addAll([
        ever(_auth.user, (user) => _onUserChanged(user == null)),
        ever(_language.current, (_) => _onLanguageChanged()),
      ]);
      _registeredToken = _preferences.pushDevice?.token;
      _isReady = true;
    } catch (error) {
      debugPrint('Push notifications are off: ${error.runtimeType}');

      return;
    }

    try {
      _initialMessage = await FirebaseMessaging.instance.getInitialMessage().timeout(_startTimeout);
    } catch (error) {
      debugPrint('The notification that opened the app was not read: ${error.runtimeType}');
    }

    // A reader who signed out while the app was closed leaves no topic behind.
    if (!_auth.isSignedIn) {
      _queueTopicSync();
    }
  }

  /// Called on the main screen after its other sheets. Asks for the permission
  /// once per install, then registers this phone and its announcement topic
  /// whenever notifications are allowed. Also opens the notification that
  /// started the app.
  Future<void> onMainScreen() async {
    await start();

    if (!_isReady || _isBusy) {
      return;
    }

    _isBusy = true;

    try {
      if (_auth.isSignedIn && await _isAllowed()) {
        _isActive = true;
        await _register();
        _queueTopicSync();
      }
    } catch (error) {
      debugPrint('Push notifications were not set up: ${error.runtimeType}');
    } finally {
      _isBusy = false;
    }

    final initial = _initialMessage;
    _initialMessage = null;

    if (initial != null) {
      await _open(initial);
    }
  }

  @override
  void onClose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }

    for (final worker in _workers) {
      worker.dispose();
    }

    if (_auth.onSignOut == _removeDevice) {
      _auth.onSignOut = null;
    }

    super.onClose();
  }

  /// The phone only shows its own question once. Later starts read the answer,
  /// which the reader may have changed in the phone settings.
  Future<bool> _isAllowed() async {
    final messaging = FirebaseMessaging.instance;
    final NotificationSettings settings;

    if (_preferences.isPushAsked) {
      settings = await messaging.getNotificationSettings();
    } else {
      // Never on top of another page or sheet; it waits for the next visit.
      // The navigator's stack is checked, since `Get.routing.route` is not tracked here.
      if (Get.currentRoute != Routes.MAIN || (Get.key.currentState?.canPop() ?? true)) {
        return false;
      }

      await _preferences.savePushAsked();
      settings = await messaging.requestPermission();
    }

    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Sends the token when it or the reader changed, or once a week.
  Future<void> _register([String? refreshedToken]) async {
    final userId = _auth.user.value?.id;
    // The server sends with FCM registration tokens. The newer register() and
    // onRegistered give an installation id for direct send, which it does not use.
    // ignore: deprecated_member_use
    final token = refreshedToken ?? await FirebaseMessaging.instance.getToken().timeout(_requestTimeout);

    if (userId == null || token == null || token.isEmpty) {
      return;
    }

    final sent = _preferences.pushDevice;

    if (sent != null &&
        sent.userId == userId &&
        sent.token == token &&
        DateTime.now().difference(sent.sentAt) < _resendEvery) {
      return;
    }

    await _account.registerDevice(token: token, platform: _platform).timeout(_requestTimeout);
    _registeredToken = token;

    // The reader may have signed out or switched accounts in the meantime.
    if (_auth.user.value?.id == userId) {
      await _preferences.savePushDevice((userId: userId, token: token, sentAt: DateTime.now()));
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (!_isActive || !_auth.isSignedIn) {
      return;
    }

    try {
      await _register(token);
    } catch (error) {
      debugPrint('The new push token was not registered: ${error.runtimeType}');
    }
  }

  void _onUserChanged(bool isSignedOut) {
    if (!isSignedOut) {
      return;
    }

    // The next reader registers this phone again under their own account.
    _isActive = false;
    unawaited(_preferences.savePushDevice(null));
    _queueTopicSync();
  }

  void _onLanguageChanged() {
    if (_isActive) {
      _queueTopicSync();
    }
  }

  /// Given to [AuthService.onSignOut]: tells the server to stop sending to this
  /// phone while the session token still works.
  Future<void> _removeDevice(String sessionToken) async {
    final token = _registeredToken;
    _registeredToken = null;

    if (token == null) {
      return;
    }

    try {
      await _account.removeDevice(token, sessionToken: sessionToken).timeout(_requestTimeout);
    } catch (error) {
      debugPrint('The device was not removed from push notifications: ${error.runtimeType}');
    }
  }

  void _queueTopicSync() {
    _topicWork = _topicWork.then((_) => _syncTopic());
  }

  /// Follows `announcements-<language>` while active and signed in, and no
  /// topic otherwise.
  Future<void> _syncTopic() async {
    final wanted = _isActive && _auth.isSignedIn ? 'announcements-${_language.current.value.code}' : null;
    final subscribed = _preferences.pushTopic;

    if (!_isReady || wanted == subscribed) {
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;

      if (subscribed != null) {
        await messaging.unsubscribeFromTopic(subscribed).timeout(_requestTimeout);
        await _preferences.savePushTopic(null);
      }

      if (wanted != null) {
        await messaging.subscribeToTopic(wanted).timeout(_requestTimeout);
        await _preferences.savePushTopic(wanted);
      }
    } catch (error) {
      debugPrint('The announcement topic was not updated: ${error.runtimeType}');
    }
  }

  /// The system shows notifications only while the app is in the background,
  /// so in front a toast shows them.
  void _showInApp(RemoteMessage message) {
    final title = message.notification?.title;
    final body = message.notification?.body;

    if (title != null && title.isNotEmpty) {
      AppToast.info(title, message: body);
    } else if (body != null && body.isNotEmpty) {
      AppToast.info(body);
    }
  }

  /// A tapped notification opens its https `link` in the browser, or the
  /// notifications page for an announcement.
  Future<void> _open(RemoteMessage message) async {
    final link = message.data['link'];
    final uri = link is String ? Uri.tryParse(link) : null;

    try {
      if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (message.data['type'] == 'announcement' &&
          _auth.isSignedIn &&
          Get.currentRoute != Routes.NOTIFICATIONS) {
        unawaited(Get.toNamed<void>(Routes.NOTIFICATIONS));
      }
    } catch (error) {
      debugPrint('The notification was not opened: ${error.runtimeType}');
    }
  }

  void _logStreamError(Object error) => debugPrint('Push notifications failed: ${error.runtimeType}');
}
