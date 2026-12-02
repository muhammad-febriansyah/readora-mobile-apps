import 'package:get/get.dart' show Trans;
import 'package:dio/dio.dart';

/// Runs a request and turns transport errors into an [ApiException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw ApiException.from(error);
  }
}

/// A failed request in words a reader understands.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.fieldErrors = const {}, this.code, this.details = const {}});

  factory ApiException.from(DioException error) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final message = body is Map && body['message'] is String ? body['message'] as String : null;
    final code = body is Map && body['code'] is String ? body['code'] as String : null;

    return switch (status) {
      422 => ApiException(message ?? _unknown, statusCode: status, fieldErrors: _fieldErrors(body)),
      429 when code != null => ApiException(message ?? _unknown, statusCode: status, code: code),
      429 => ApiException('Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.'.tr, statusCode: status),
      402 => ApiException(
        message ?? _unknown,
        statusCode: status,
        code: code,
        details: {
          if (body is Map)
            for (final MapEntry(:key, :value) in body.entries)
              if (key is String && value is int) key: value,
        },
      ),
      400 || 401 || 403 || 404 || 409 => ApiException(message ?? _unknown, statusCode: status, code: code),
      null when error.type != DioExceptionType.unknown || error.error != null => ApiException(
        'Tidak bisa terhubung ke server. Periksa koneksi internet kamu.'.tr,
      ),
      _ => ApiException(_unknown, statusCode: status),
    };
  }

  static String get _unknown => 'Terjadi kesalahan. Coba lagi nanti.'.tr;

  final String message;

  /// Null when the server could not be reached.
  final int? statusCode;

  /// Why the server refused, such as `ai_quota_exceeded`. Most answers have none.
  final String? code;

  /// Numbers that come with a refusal, such as `token_cost` on a 402.
  final Map<String, int> details;

  /// The first message for each form field.
  final Map<String, String> fieldErrors;

  static Map<String, String> _fieldErrors(Object? body) {
    final errors = body is Map ? body['errors'] : null;

    return {
      if (errors is Map)
        for (final MapEntry(:key, :value) in errors.entries)
          if (key is String && value is List && value.firstOrNull is String) key: value.first as String,
    };
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
