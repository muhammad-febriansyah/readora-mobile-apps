import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/libbi.dart';
import '../../../data/models/library_item.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/assistant_repository.dart';
import '../../../data/repositories/library_repository.dart';
import '../../../routes/app_pages.dart';
import '../../assistant_chat/libbi_room_opening.dart';

/// The Libbi tab: which book to talk about, and the rooms so far.
class AssistantController extends GetxController {
  AssistantController({required this._assistant, required this._library, required this.auth, required this._language});

  final AssistantRepository _assistant;
  final LibraryRepository _library;
  final AuthService auth;
  final LanguageService _language;
  late final Worker _languageWorker;

  /// Null until the first successful load.
  final status = Rxn<LibbiStatus>();
  final rooms = <LibbiRoomItem>[].obs;

  /// The books the reader is in the middle of, with how far they got.
  final reading = <LibraryItem>[].obs;
  final error = RxnString();
  int _request = 0;

  bool get isMember => auth.user.value?.membershipName != null || (status.value?.isAvailable ?? false);

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(_language.current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    super.onClose();
  }

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && status.value == null) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final message = await _fetch();

    if (message != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetch() async {
    final request = ++_request;

    try {
      final [loadedStatus as LibbiStatus, loadedRooms as List<LibbiRoomItem>, loadedReading as LibraryPage] =
          await Future.wait<Object>([_assistant.status(), _assistant.rooms(), _library.load(LibraryShelf.reading)]);

      if (!isClosed && request == _request) {
        status.value = loadedStatus;
        rooms.assignAll(loadedRooms);
        reading.assignAll(loadedReading.items.take(3));
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _request ? null : exception.message;
    }
  }

  Future<void> openBook(BookItem book) => _open(LibbiRoomOpening(book: book));

  Future<void> openRoom(LibbiRoomItem room) =>
      _open(LibbiRoomOpening(book: room.book, conversationId: room.book == null ? room.id : null));

  Future<void> openChat() => _open(const LibbiRoomOpening());

  Future<void> _open(LibbiRoomOpening opening) async {
    await opening.open();
    await _fetch();
  }

  Future<void> openPlans() async {
    await Get.toNamed<void>(Routes.PLANS);
    await auth.refreshUser();
    await _fetch();
  }
}
