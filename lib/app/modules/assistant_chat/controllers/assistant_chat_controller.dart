import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/libbi.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/annotation_repository.dart';
import '../../../data/repositories/assistant_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';
import '../../reader/controllers/reader_controller.dart';
import '../libbi_room_opening.dart';

class AssistantChatController extends GetxController {
  AssistantChatController({
    required this.opening,
    required this._repository,
    required this._annotations,
    required this._auth,
    required this._language,
  });

  static const maxLength = 1000;

  final LibbiRoomOpening opening;
  final AssistantRepository _repository;
  final AnnotationRepository _annotations;
  final AuthService _auth;
  final LanguageService _language;
  late final Worker _languageWorker;

  late final text = TextEditingController(text: opening.draft);

  /// Null until the first successful load.
  final room = Rxn<LibbiRoom>();
  final status = Rxn<LibbiStatus>();
  final error = RxnString();
  final messages = <LibbiMessage>[].obs;

  /// What is on its way to Libbi.
  final pending = RxnString();
  final mode = LibbiMode.ask.obs;

  /// Null for the whole book.
  final chapterId = RxnInt();
  final savedNotes = <int>{}.obs;

  int? _conversationId;
  int _request = 0;

  BookItem? get book => room.value?.book ?? opening.book;

  LibbiUsage? get usage => status.value?.usage;

  bool get isSending => pending.value != null;

  /// Whether the reader is a member. Others see an invitation instead of the field.
  bool get isMember => _auth.user.value?.membershipName != null || (status.value?.isAvailable ?? false);

  LibbiChapter? get chapter => room.value?.chapters.where((chapter) => chapter.id == chapterId.value).firstOrNull;

  /// The quiz question that waits for an answer.
  LibbiQuiz? get openQuiz {
    final quiz = messages.lastOrNull?.quiz;

    return quiz?.question == null ? null : quiz;
  }

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(_language.current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    text.dispose();
    super.onClose();
  }

  Future<void> load() async {
    final request = ++_request;
    error.value = null;

    try {
      final [loadedRoom as LibbiRoom, loadedStatus as LibbiStatus] = await Future.wait<Object>([
        _loadRoom(),
        _repository.status(),
      ]);

      if (isClosed || request != _request) {
        return;
      }

      final isFirst = room.value == null;
      room.value = loadedRoom;
      status.value = loadedStatus;

      if (!isSending) {
        _conversationId = loadedRoom.conversationId ?? _conversationId;
        messages.assignAll(loadedRoom.messages);
      }

      final wanted = isFirst ? opening.chapterId : chapterId.value;
      chapterId.value = loadedRoom.chapters.any((chapter) => chapter.id == wanted) ? wanted : null;

      if (openQuiz != null) {
        mode.value = LibbiMode.quiz;
      }
    } on ApiException catch (exception) {
      if (!isClosed && request == _request && room.value == null) {
        error.value = exception.message;
      }
    }
  }

  Future<LibbiRoom> _loadRoom() async {
    final slug = opening.book?.slug;
    final id = opening.conversationId ?? (slug == null ? _conversationId : null);

    return slug != null
        ? _repository.bookRoom(slug)
        : id != null
        ? _repository.chat(id)
        : const LibbiRoom(messages: []);
  }

  void showChapter(int? id) => chapterId.value = id;

  /// A quiz starts at once. The other modes wait for the first words of the reader.
  Future<void> start(LibbiMode value) async {
    mode.value = value;

    if (value == LibbiMode.quiz) {
      await _send('Uji pemahamanku tentang buku ini.'.tr);
    }
  }

  /// Leaves the quiz; its last question stays in the room unanswered.
  void stopQuiz() => mode.value = LibbiMode.ask;

  Future<void> submit() async {
    final message = text.text.trim();

    if (message.isNotEmpty && !isSending) {
      text.clear();
      await _send(message, restoreOnFailure: true);
    }
  }

  Future<void> ask(String message) => _send(message);

  Future<void> _send(String message, {bool restoreOnFailure = false}) async {
    if (isSending || message.trim().isEmpty) {
      return;
    }

    pending.value = message;

    try {
      final sent = await _repository.send(
        message,
        mode: mode.value,
        conversationId: _conversationId,
        bookSlug: opening.book?.slug,
        chapterId: chapterId.value,
      );

      if (isClosed) {
        return;
      }

      _conversationId = sent.conversationId;
      messages.addAll([
        // Its own id is only known after a reload, and nothing needs it.
        LibbiMessage(id: -sent.message.id, isFromReader: true, content: message),
        sent.message,
      ]);

      if (sent.usage case final usage?) {
        status.value = LibbiStatus(isAvailable: true, usage: usage);
      }

      // A finished quiz goes back to a normal talk.
      if (mode.value == LibbiMode.quiz && openQuiz == null) {
        mode.value = LibbiMode.ask;
      }
    } on ApiException catch (exception) {
      if (isClosed) {
        return;
      }

      if (restoreOnFailure && text.text.isEmpty) {
        text.text = message;
      }

      if (exception.code == 'ai_quota_exceeded') {
        AppToast.warning('Pesan hari ini habis'.tr, message: 'Kuota harianmu terisi lagi besok.'.tr);
        await _refreshStatus();
      } else {
        AppToast.error('Libbi belum bisa menjawab'.tr, message: exception.message);
      }
    } finally {
      if (!isClosed) {
        pending.value = null;
      }
    }
  }

  Future<void> _refreshStatus() async {
    try {
      final loaded = await _repository.status();

      if (!isClosed) {
        status.value = loaded;
      }
    } on ApiException catch (_) {
      return;
    }
  }

  Future<void> copy(LibbiMessage message) async {
    await Clipboard.setData(ClipboardData(text: message.content.replaceAll('**', '')));
    AppToast.success('Jawaban disalin'.tr);
  }

  Future<void> saveNote(LibbiMessage message) async {
    final bookId = book?.id;

    if (bookId == null || !savedNotes.add(message.id)) {
      return;
    }

    try {
      await _annotations.addNote(bookId: bookId, body: message.content.replaceAll('**', ''), isFromLibbi: true);
      AppToast.success('Disimpan ke catatan'.tr);
    } on ApiException catch (exception) {
      savedNotes.remove(message.id);
      AppToast.error('Catatan gagal disimpan'.tr, message: exception.message);
    }
  }

  Future<void> report(LibbiMessage message, {required String reason, String? note}) async {
    try {
      await _repository.report(message.id, reason: reason, note: note);

      if (!isClosed) {
        messages.assignAll([for (final old in messages) old.id == message.id ? old.asReported() : old]);
      }

      AppToast.success('Laporan terkirim'.tr, message: 'Terima kasih sudah membantu.'.tr);
    } on ApiException catch (exception) {
      AppToast.error('Laporan gagal dikirim'.tr, message: exception.message);
    }
  }

  /// Back to the open reader when there is one, so a summary is never open twice.
  Future<void> openSource(LibbiSource source) async {
    final slug = book?.slug;

    if (slug == null) {
      return;
    }

    final tag = ReaderController.tagOf(slug, source.summaryId);
    final link = AppLinks.reader(slug: slug, summaryId: source.summaryId);

    if (Get.isRegistered<ReaderController>(tag: tag)) {
      Get.find<ReaderController>(tag: tag).showChapterWithId(source.chapterId);
      Get.until((route) => route.settings.name == link || route.isFirst);
    } else {
      await Get.toNamed<void>(link, arguments: ReaderOpening(chapterId: source.chapterId));
    }
  }

  Future<void> openBook(BookItem book) async =>
      Get.toNamed<void>(AppLinks.bookDetail(book.slug), arguments: BookOpening(book: book));

  Future<void> openTokens() async {
    await Get.toNamed<void>(Routes.AI_TOKENS);
    await _refreshStatus();
  }

  Future<void> openPlans() async {
    await Get.toNamed<void>(Routes.PLANS);
    await _auth.refreshUser();
    await _refreshStatus();
  }

  bool get canDelete => _conversationId != null;

  Future<void> delete() async {
    final id = _conversationId;

    if (id == null || isSending) {
      return;
    }

    final isConfirmed = await AppDialog.confirm(
      title: 'Hapus ruang ini?'.tr,
      message: 'Semua pesannya hilang dan tidak bisa dikembalikan. Kuota pesan tidak kembali.'.tr,
      confirmLabel: 'Hapus ruang'.tr,
      isDestructive: true,
    );

    if (!isConfirmed) {
      return;
    }

    try {
      await _repository.delete(id);

      // The reader may have left already; going back again would close the page behind.
      if (isClosed) {
        return;
      }

      AppToast.success('Ruang dihapus'.tr);
      Get.back<void>();
    } on ApiException catch (exception) {
      AppToast.error('Ruang gagal dihapus'.tr, message: exception.message);
    }
  }
}
