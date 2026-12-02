import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readora/app/core/config/app_config.dart';

void main() {
  AppConfig config(
    String? url, {
    TargetPlatform platform = TargetPlatform.iOS,
    bool isDevelopment = true,
  }) => AppConfig.fromEnv({'API_URL': ?url}, platform: platform, isDevelopment: isDevelopment);

  for (final (name, url, platform, isDevelopment, expected) in [
    ('Android emulator', 'http://localhost:8000/api/v1', TargetPlatform.android, true, 'http://10.0.2.2:8000/api/v1'),
    ('iOS simulator', 'http://localhost:8000/api/v1', TargetPlatform.iOS, true, 'http://localhost:8000/api/v1'),
    ('real phone', 'http://192.168.1.10:8000/api/v1', TargetPlatform.android, true, 'http://192.168.1.10:8000/api/v1'),
    ('release', 'https://readora.test/api/v1', TargetPlatform.android, false, 'https://readora.test/api/v1'),
    ('release never rewrites', 'http://localhost/api/v1', TargetPlatform.android, false, 'http://localhost/api/v1'),
    ('missing value', null, TargetPlatform.iOS, true, 'http://localhost:8000/api/v1'),
    ('blank value', '  ', TargetPlatform.iOS, true, 'http://localhost:8000/api/v1'),
  ]) {
    test('API address: $name', () {
      expect(config(url, platform: platform, isDevelopment: isDevelopment).apiUrl.toString(), expected);
    });
  }

  test('local file URLs use the address the phone can reach', () {
    final android = config('http://localhost:8000/api/v1', platform: TargetPlatform.android);

    expect(android.mediaUrl('http://localhost:8000/storage/logo.png'), 'http://10.0.2.2:8000/storage/logo.png');
    expect(android.mediaUrl('https://cdn.readora.test/logo.png'), 'https://cdn.readora.test/logo.png');
    expect(android.mediaUrl(null), isNull);
  });

  test('release builds leave file URLs alone', () {
    final release = config('https://readora.test/api/v1', isDevelopment: false);

    expect(release.mediaUrl('http://localhost:8000/storage/logo.png'), 'http://localhost:8000/storage/logo.png');
  });
}
