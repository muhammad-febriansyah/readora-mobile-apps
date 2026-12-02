import 'package:get/get.dart';

import '../../../data/repositories/reading_repository.dart';
import '../controllers/audio_player_controller.dart';

class AudioPlayerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AudioPlayerController>(
      () => AudioPlayerController(
        slug: Get.parameters['slug'] ?? '',
        summaryId: int.tryParse(Get.parameters['summaryId'] ?? '') ?? 0,
        reading: ReadingRepository(Get.find()),
        playback: Get.find(),
        settings: Get.find(),
      ),
    );
  }
}
