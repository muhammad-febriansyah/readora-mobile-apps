import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' show Get, GetResetExt;
import 'package:readora/app/data/models/site_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  const answer = {
    'data': {
      'name': 'Readora Baru',
      'tagline': 'Baca lebih cepat',
      'logo_url': 'http://localhost:8000/storage/logo.png',
      'languages': ['id', 'en'],
      'default_locale': 'en',
      'contact': {'email': 'halo@readora.test', 'phone': null, 'address': '', 'whatsapp': '+628123456789'},
      'social': {'instagram': 'https://instagram.com/readora', 'tiktok': null},
    },
  };

  Future<SharedPreferences> store([Map<String, Object> values = const {}]) {
    SharedPreferences.setMockInitialValues(values);

    return SharedPreferences.getInstance();
  }

  test('settings come from the API and are remembered for the next start', () async {
    final device = await store();
    late Uri requested;
    final site = putServices(
      store: device,
      respond: (request) {
        requested = request.uri;

        return (200, answer);
      },
    );
    await site.refreshSettings();

    expect(requested.path, '/api/v1/settings');
    expect(site.settings.value.name, 'Readora Baru');
    expect(site.settings.value.contactEmail, 'halo@readora.test');
    expect(site.settings.value.contactAddress, isNull);
    expect(site.settings.value.social, {'instagram': 'https://instagram.com/readora'});

    Get.reset();
    expect(putServices(store: device).settings.value.name, 'Readora Baru');
  });

  for (final (name, status, body) in [
    ('the server fails', 500, const <String, Object>{}),
    ('the answer is not JSON', 200, 'bukan json'),
    ('the data is missing', 200, const <String, Object>{}),
    ('the answer is a list', 200, const <Object>[]),
  ]) {
    test('the known settings stay when $name', () async {
      final device = await store({'site_settings': '{"name":"Tersimpan"}'});
      final site = putServices(store: device, respond: (_) => (status, body));
      await site.refreshSettings();

      expect(site.settings.value.name, 'Tersimpan');
    });
  }

  test('the known settings stay when there is no connection', () async {
    final site = putServices(respond: (_) => throw const SocketException('offline'));
    await site.refreshSettings();

    expect(site.settings.value.name, 'Readora');
  });

  for (final cache in ['rusak', '[]', '{"name":5,"languages":"id","social":[],"contact":1}']) {
    test('a broken cache falls back to the defaults: $cache', () async {
      final site = putServices(store: await store({'site_settings': cache}));

      expect(site.settings.value.name, 'Readora');
      expect(site.settings.value.languages, ['id']);
    });
  }

  test('a removed logo disappears after the refresh', () async {
    final device = await store({'site_settings': '{"logo_url":"http://localhost:8000/storage/lama.png"}'});
    final site = putServices(
      store: device,
      respond: (RequestOptions _) => (200, {'data': {'name': 'Readora', 'logo_url': null}}),
    );
    expect(site.logoUrl, isNotNull);
    await site.refreshSettings();

    expect(site.logoUrl, isNull);
  });

  test('an answer from an older API still works', () {
    expect(SiteSettings.fromJson(const {}).name, 'Readora');
  });
}
