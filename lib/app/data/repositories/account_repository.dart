import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/paged_controller.dart';
import '../../core/utils/reader_clock.dart';
import '../models/account.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// Everything behind the profile tab. Every method throws an [ApiException].
class AccountRepository {
  const AccountRepository(this._api);

  final Dio _api;

  static ApiException get _incomplete => ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);

  Future<Map<String, dynamic>> _get(String path, [Map<String, Object>? query]) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>(path, queryParameters: query));

    return response.data ?? const {};
  }

  Future<AccountOverview> overview() async {
    final body = await _get('/me/overview', {'utc_offset': ReaderClock.utcOffsetMinutes});
    final data = body['data'];

    return data is Map<String, dynamic> ? AccountOverview.fromJson(data) : throw _incomplete;
  }

  Future<void> updateProfile({required String name, required String email, String? phone, String? address}) =>
      guardApi(() => _api.patch<void>('/me', data: {'name': name, 'email': email, 'phone': phone, 'address': address}));

  Future<void> updateAvatar(String path) => guardApi(
    () async => _api.post<void>(
      '/me/avatar',
      data: FormData.fromMap({'avatar': await MultipartFile.fromFile(path)}),
      options: Options(sendTimeout: const Duration(seconds: 60)),
    ),
  );

  Future<void> deleteAvatar() => guardApi(() => _api.delete<void>('/me/avatar'));

  /// Null when the plan has no seats to share.
  Future<SeatPlan?> seats() async => SeatPlan.tryParse((await _get('/me/seats'))['data']);

  Future<String> invite() async {
    final response = await guardApi(() => _api.post<Map<String, dynamic>>('/me/seats/invites'));
    final data = response.data?['data'];
    final code = data is Map ? data['code'] : null;

    return code is String ? code : throw _incomplete;
  }

  Future<void> cancelInvite(int id) => guardApi(() => _api.delete<void>('/me/seats/invites/$id'));

  Future<void> removeSeat(int id) => guardApi(() => _api.delete<void>('/me/seats/$id'));

  Future<void> redeem(String code) => guardApi(() => _api.post<void>('/me/seats/redeem', data: {'code': code}));

  Future<Paged<OrderItem>> orders({int page = 1}) async {
    final body = await _get('/orders', {'page': page});

    return Paged.fromBody(body, listOf(body['data'], OrderItem.tryParse), page: page);
  }

  Future<void> requestRefund(int orderId, String reason) =>
      guardApi(() => _api.post<void>('/orders/$orderId/refund', data: {'reason': reason}));

  /// Only place names. The coordinates never leave the phone.
  Future<void> updateLocation({String? city, String? province, String? country, String? countryCode}) => guardApi(
    () => _api.put<void>(
      '/me/location',
      data: {'city': city, 'province': province, 'country': country, 'country_code': countryCode},
    ),
  );

  Future<void> removeLocation() => guardApi(() => _api.delete<void>('/me/location'));

  /// Lets the server send push notifications to this phone. [platform] is
  /// `android` or `ios`.
  Future<void> registerDevice({required String token, required String platform}) =>
      guardApi(() => _api.put<void>('/devices', data: {'token': token, 'platform': platform}));

  /// Stops push notifications to this phone. Signing out passes the
  /// [sessionToken] that the phone already forgot, before the server ends it.
  Future<void> removeDevice(String token, {String? sessionToken}) => guardApi(
    () => _api.delete<void>(
      '/devices',
      data: {'token': token},
      options: sessionToken == null ? null : Options(headers: {'Authorization': 'Bearer $sessionToken'}),
    ),
  );

  Future<List<LeaderboardRow>> leaderboard({required bool isThisWeek}) async {
    final body = await _get('/leaderboard', {'period': isThisWeek ? 'week' : 'all'});

    return listOf(body['data'], LeaderboardRow.tryParse);
  }

  Future<void> showOnLeaderboard({required bool isShown}) =>
      guardApi(() => _api.put<void>('/me/leaderboard', data: {'show_on_leaderboard': isShown}));

  /// [unreadCount] is null from older servers.
  Future<({Paged<NotificationItem> page, int? unreadCount})> notifications({int page = 1}) async {
    final body = await _get('/notifications', {'page': page});
    final meta = body['meta'];
    final unread = meta is Map ? meta['unread_count'] : null;

    return (
      page: Paged.fromBody(body, listOf(body['data'], NotificationItem.tryParse), page: page),
      unreadCount: unread is int ? unread : null,
    );
  }

  Future<void> markRead(int id) => guardApi(() => _api.post<void>('/notifications/$id/read'));

  /// What is still unread afterwards, usually 0.
  Future<int> markAllRead() async {
    final response = await guardApi(() => _api.post<Map<String, dynamic>>('/notifications/read-all'));
    final data = response.data?['data'];
    final unread = data is Map ? data['unread_count'] : null;

    return unread is int ? unread : 0;
  }

  Future<List<FaqItem>> faqs() async => listOf((await _get('/faqs'))['data'], FaqItem.tryParse);

  Future<({String title, String html, DateTime? updatedAt})> page(String slug) async {
    final data = (await _get('/pages/${Uri.encodeComponent(slug)}'))['data'];
    final title = data is Map ? data['title'] : null;
    final html = data is Map ? data['body'] : null;
    final updatedAt = data is Map ? DateTime.tryParse('${data['updated_at']}')?.toLocal() : null;

    return title is String && html is String ? (title: title, html: html, updatedAt: updatedAt) : throw _incomplete;
  }

  Future<Paged<BlockedUser>> blocks({int page = 1}) async {
    final body = await _get('/blocks', {'page': page});

    return Paged.fromBody(body, listOf(body['data'], BlockedUser.tryParse), page: page);
  }

  Future<void> unblock(int id) => guardApi(() => _api.delete<void>('/blocks/$id'));
}
