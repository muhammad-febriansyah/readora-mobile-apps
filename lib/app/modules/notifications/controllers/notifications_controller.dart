import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

class NotificationsController extends PagedController<NotificationItem> {
  NotificationsController(this._repository);

  final AccountRepository _repository;

  /// All unread notifications, also those on pages not loaded yet.
  final unreadCount = 0.obs;
  final isMarkingAll = false.obs;

  @override
  Future<Paged<NotificationItem>> fetch(int page) async {
    final loaded = await _repository.notifications(page: page);

    if (loaded.unreadCount case final count?) {
      unreadCount.value = count;
    } else if (page == 1) {
      // Older servers do not count, so the first page does.
      unreadCount.value = loaded.page.items.where((item) => !item.isRead).length;
    }

    return loaded.page;
  }

  @override
  Object keyOf(NotificationItem item) => item.id;

  bool get hasUnread => unreadCount.value > 0 || (list.value?.items.any((item) => !item.isRead) ?? false);

  Future<void> markRead(NotificationItem item) async {
    if (item.isRead) {
      return;
    }

    replace(item.asRead());
    unreadCount.value = (unreadCount.value - 1).clamp(0, unreadCount.value);

    try {
      await _repository.markRead(item.id);
    } on ApiException catch (error) {
      debugPrint('The notification stays unread: ${error.statusCode}');
    }
  }

  /// Every row turns read at once, and back if the server refuses.
  Future<void> markAllRead() async {
    final before = list.value;
    final unreadBefore = unreadCount.value;

    if (before == null || isMarkingAll.value) {
      return;
    }

    isMarkingAll.value = true;
    list.value = Paged(
      items: [for (final item in before.items) item.asRead()],
      page: before.page,
      lastPage: before.lastPage,
      total: before.total,
    );
    unreadCount.value = 0;

    try {
      unreadCount.value = await _repository.markAllRead();
    } on ApiException catch (exception) {
      if (!isClosed) {
        list.value = before;
        unreadCount.value = unreadBefore;
      }

      AppToast.error('Notifikasi belum ditandai dibaca'.tr, message: exception.message);
    } finally {
      if (!isClosed) {
        isMarkingAll.value = false;
      }
    }
  }
}
