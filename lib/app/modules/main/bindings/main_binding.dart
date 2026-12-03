import 'package:get/get.dart';

import '../../assistant/bindings/assistant_binding.dart';
import '../../explore/bindings/explore_binding.dart';
import '../../home/bindings/home_binding.dart';
import '../../library/bindings/library_binding.dart';
import '../../profile/bindings/profile_binding.dart';
import '../controllers/main_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController());

    // Tabs are not opened by a route, so their bindings run here.
    HomeBinding().dependencies();
    ExploreBinding().dependencies();
    LibraryBinding().dependencies();
    AssistantBinding().dependencies();
    ProfileBinding().dependencies();
  }
}
