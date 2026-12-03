import 'package:flutter/foundation.dart';

/// Where the API lives. Read from `.env`, see `.env.example`.
class AppConfig {
  const AppConfig({required this.apiUrl, this.isDevelopment = false, this.googleServerClientId});

  factory AppConfig.fromEnv(Map<String, String> env, {bool isDevelopment = !kReleaseMode, TargetPlatform? platform}) {
    final configured = env['API_URL']?.trim() ?? '';
    var apiUrl = Uri.tryParse(configured.isEmpty ? _localApi : configured) ?? Uri.parse(_localApi);

    // The Android emulator reaches the computer under its own address.
    if (isDevelopment && (platform ?? defaultTargetPlatform) == TargetPlatform.android && _isLocal(apiUrl)) {
      apiUrl = apiUrl.replace(host: '10.0.2.2');
    }

    final googleClientId = env['GOOGLE_SERVER_CLIENT_ID']?.trim() ?? '';

    return AppConfig(
      apiUrl: apiUrl,
      isDevelopment: isDevelopment,
      googleServerClientId: googleClientId.isEmpty ? null : googleClientId,
    );
  }

  static const _localApi = 'http://localhost:8000/api/v1';

  final Uri apiUrl;
  final bool isDevelopment;

  /// The web client ID that Google Sign-In tokens are made for, so the API can
  /// check them. Without it the Google button says sign-in is not available.
  final String? googleServerClientId;

  /// During development the API builds file URLs from its own `localhost`,
  /// which a phone cannot reach. They get the address the phone uses.
  String? mediaUrl(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);

    if (uri == null || !isDevelopment || !_isLocal(uri)) {
      return url;
    }

    return uri.replace(scheme: apiUrl.scheme, host: apiUrl.host, port: apiUrl.port).toString();
  }

  /// A page of the website, which lives on the same host as the API.
  String webUrl(String path) => apiUrl.replace(path: path, query: null, fragment: null).toString();

  static bool _isLocal(Uri uri) => uri.host == 'localhost' || uri.host == '127.0.0.1';
}
