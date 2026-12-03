import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';

/// The one Dio instance that talks to the Readora API.
///
/// [language] is asked on every request, so a new choice works at once.
Dio createApiClient(AppConfig config, {String Function()? language}) {
  final client = Dio(
    BaseOptions(
      baseUrl: config.apiUrl.toString(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      // A redirect could carry the token to another host.
      followRedirects: false,
      headers: {'Accept': 'application/json'},
    ),
  );

  client.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        // Passwords and tokens never leave a release build without encryption.
        if (!config.isDevelopment && options.uri.scheme != 'https') {
          handler.reject(
            DioException(requestOptions: options, error: StateError('API_URL must use HTTPS in a release build.')),
          );

          return;
        }

        if (language != null) {
          options.headers['Accept-Language'] = language();
        }

        handler.next(options);
      },
    ),
  );

  return client;
}
