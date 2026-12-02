import 'package:flutter/foundation.dart';

import '../../../core/utils/paged_controller.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

class NotificationsController extends PagedController<NotificationItem> {
  NotificationsController(this._repository);

  final AccountRepository _repository;

  @override
  Future<Paged<NotificationItem>> fetch(int page) => _repository.notifications(page: page);

  @override
  Object keyOf(NotificationItem item) => item.id;

  Future<void> markRead(NotificationItem item) async {
    if (item.isRead) {
      return;
    }

    replace(item.asRead());

    try {
      await _repository.markRead(item.id);
    } on ApiException catch (error) {
      debugPrint('The notification stays unread: ${error.statusCode}');
    }
  }
}
