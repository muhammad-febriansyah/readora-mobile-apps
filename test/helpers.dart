import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:dio/dio.dart';
import 'package:get/get.dart' show Get, Inst, LocalesIntl;
import 'package:readora/app/core/config/app_config.dart';
import 'package:readora/app/core/services/app_preferences.dart';
import 'package:readora/app/core/services/auth_service.dart';
import 'package:readora/app/core/services/language_service.dart';
import 'package:readora/app/core/services/logo_store.dart';
import 'package:readora/app/core/services/secure_store.dart';
import 'package:readora/app/core/services/site_service.dart';
import 'package:readora/app/data/models/app_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fonts cannot be downloaded in tests, so only errors about loading them are ignored.
Future<void> withoutFontLoading(Future<void> Function() body) {
  final done = Completer<void>();

  runZonedGuarded(
    () async {
      await body();
      done.complete();
    },
    (error, stack) {
      if (!error.toString().contains('allowRuntimeFetching') && !done.isCompleted) {
        done.completeError(error, stack);
      }
    },
  );

  return done.future;
}

/// Answers every request from a function instead of the network.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.respond);

  final (int, Object?) Function(RequestOptions request) respond;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? body, Future<void>? cancel) async {
    final (status, json) = respond(options);

    return ResponseBody.fromString(
      json is String ? json : jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class MemorySecureStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Remembers nothing, because tests have no device storage.
class NoLogoStore extends LogoStore {
  const NoLogoStore();

  @override
  Future<Uint8List?> read(String url) async => null;

  @override
  Future<void> write(String url, Uint8List bytes) async {}

  @override
  Future<void> clear() async {}
}

/// Registers what `main()` registers, without a network.
SiteService putServices({SharedPreferences? store, bool isSignedIn = true, (int, Object?) Function(RequestOptions request)? respond}) {
  final preferences = Get.put(AppPreferences(store), permanent: true);
  Get.put(LanguageService(preferences), permanent: true);
  Get.locale = const Locale('id');
  final config = AppConfig(apiUrl: Uri.parse('http://localhost:8000/api/v1'));
  final api = Dio(BaseOptions(baseUrl: config.apiUrl.toString()))
    ..httpClientAdapter = FakeApi(respond ?? (_) => (503, const <String, Object>{}));

  final auth = Get.put(
    AuthService(api: api, config: config, preferences: preferences, store: MemorySecureStore()),
    permanent: true,
  );

  if (isSignedIn) {
    auth.user.value = const AppUser(id: 1, name: 'Sinta', email: 'sinta@readora.test');
  }

  return Get.put(SiteService(api: api, config: config, preferences: preferences, logoStore: const NoLogoStore()), permanent: true);
}
