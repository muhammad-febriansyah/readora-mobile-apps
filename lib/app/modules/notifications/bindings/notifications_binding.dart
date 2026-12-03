import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/notifications_controller.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationsController>(() => NotificationsController(AccountRepository(Get.find())));
  }
}
