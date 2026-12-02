import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/leaderboard_controller.dart';

class LeaderboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeaderboardController>(() => LeaderboardController(AccountRepository(Get.find())));
  }
}
