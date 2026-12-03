import 'package:get/get.dart';

import '../../../core/services/playback_service.dart';
import '../../../core/services/reader_settings.dart';
import '../../../data/models/readable_summary.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/reading_repository.dart';
import '../../../routes/app_pages.dart';

class AudioPlayerController extends GetxController {
  AudioPlayerController({
    required this.slug,
    required this.summaryId,
    required this._reading,
    required this.playback,
    required this.settings,
  });

  final String slug;
  final int summaryId;
  final ReadingRepository _reading;
  final PlaybackService playback;
  final ReaderSettings settings;

  final loadError = RxnString();

  /// The book is free to read, but its audio needs a membership.
  final isLocked = false.obs;
  final showsText = false.obs;

  /// Where the handle is while it is dragged.
  final dragged = Rxn<Duration>();

  ReadableSummary? get summary => playback.isCurrent(slug, summaryId) ? playback.summary.value : null;

  @override
  void onInit() {
    super.onInit();

    if (summary == null) {
      load();
    }
  }

  Future<void> load() async {
    loadError.value = null;

    try {
      final loaded = await _reading.load(slug, summaryId);

      if (isClosed) {
        return;
      }

      isLocked.value = loaded.isLocked;

      if (loaded.audio == null) {
        loadError.value = loaded.isLocked
            ? 'Berlangganan untuk mendengarkan buku ini.'.tr
            : 'Audio buku ini belum tersedia'.tr;
      } else {
        await playback.open(loaded);
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        loadError.value = error.message;
      }
    }
  }

  Future<void> openPlans() async {
    await Get.toNamed<void>(Routes.PLANS);
    await load();
  }
}
