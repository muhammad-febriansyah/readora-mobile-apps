import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/book_comment.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/membership_plan.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/comment_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';
import '../../assistant_chat/libbi_room_opening.dart';
import '../views/widgets/comment_composer.dart';

enum BookTab { summary, author, comments }

class BookDetailController extends GetxController {
  BookDetailController({
    required this.slug,
    required this.opening,
    required this._books,
    required this._comments,
    required this.auth,
    required this._language,
  });

  final String slug;

  /// Null when the page was opened by a link.
  final BookOpening? opening;

  final BookRepository _books;
  final CommentRepository _comments;
  final AuthService auth;
  final LanguageService _language;
  late final Worker _languageWorker;

  /// Null until the first successful load.
  final detail = Rxn<BookDetail>();

  /// Null unless the page could not be loaded and there is nothing to show.
  final loadError = RxnString();

  final tab = BookTab.summary.obs;
  final selectedSummaryId = RxnInt();
  final isSaved = false.obs;
  final isSaving = false.obs;
  final isLiked = false.obs;
  final likesCount = 0.obs;

  final comments = <BookComment>[].obs;
  final commentsTotal = 0.obs;
  final areCommentsLoading = false.obs;
  final commentsError = RxnString();

  CommentPage? _commentPage;
  int _lastRequest = 0;
  int _lastCommentRequest = 0;
  bool _isChangingLiked = false;

  /// The book itself is known before the rest is loaded.
  BookItem? get book => detail.value?.book ?? opening?.book;

  DetailSummary? get selectedSummary {
    final summaries = detail.value?.summaries ?? const <DetailSummary>[];

    return summaries.where((summary) => summary.id == selectedSummaryId.value).firstOrNull ??
        detail.value?.suggestedSummary;
  }

  bool get canComment => auth.user.value?.isEmailVerified ?? false;

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(_language.current, (_) {
      load();
      _reloadComments();
    });
    load();

    if (opening?.showsComments ?? false) {
      showTab(BookTab.comments);
    }
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    super.onClose();
  }

  Future<void> load() async {
    loadError.value = null;
    final error = await _fetch();

    if (error != null && detail.value == null) {
      loadError.value = error;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final (error, _) = await (_fetch(), _reloadComments()).wait;

    if (error != null) {
      AppToast.error('Buku gagal dimuat ulang'.tr, message: error);
    }

    return error == null;
  }

  Future<String?> _fetch() async {
    final request = ++_lastRequest;

    try {
      final loaded = await _books.detail(slug);

      if (!isClosed && request == _lastRequest) {
        detail.value = loaded;
        commentsTotal.value = loaded.commentsCount;

        if (!_isChangingLiked) {
          isLiked.value = loaded.isLiked;
          likesCount.value = loaded.likesCount;
        }

        // A save that is still running knows better.
        if (!isSaving.value) {
          isSaved.value = loaded.isSaved;
        }
      }

      return null;
    } on ApiException catch (error) {
      return isClosed || request != _lastRequest ? null : error.message;
    }
  }

  void showTab(BookTab value) {
    tab.value = value;

    if (value == BookTab.comments && _commentPage == null && !areCommentsLoading.value) {
      loadComments();
    }
  }

  /// Changes at once and goes back when the server refuses.
  Future<void> toggleSaved() async {
    if (isSaving.value || detail.value == null) {
      return;
    }

    final target = !isSaved.value;
    isSaving.value = true;
    isSaved.value = target;

    try {
      await _books.setSaved(slug, isSaved: target);

      if (!isClosed) {
        AppToast.success(target ? 'Buku disimpan'.tr : 'Buku dihapus dari simpanan'.tr);
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        isSaved.value = !target;
        AppToast.error('Gagal mengubah simpanan'.tr, message: error.message);
      }
    } finally {
      if (!isClosed) {
        isSaving.value = false;
      }
    }
  }

  /// Changes at once and goes back when the server refuses.
  Future<void> toggleLiked() async {
    if (_isChangingLiked || detail.value == null) {
      return;
    }

    _isChangingLiked = true;
    final target = !isLiked.value;
    final before = likesCount.value;
    isLiked.value = target;
    likesCount.value = math.max(0, before + (target ? 1 : -1));

    try {
      final count = await _books.setLiked(slug, isLiked: target);

      if (!isClosed) {
        likesCount.value = count;
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        isLiked.value = !target;
        likesCount.value = before;
        AppToast.error('Gagal mengubah suka'.tr, message: error.message);
      }
    } finally {
      _isChangingLiked = false;
    }
  }

  Future<void> read() async {
    final summary = selectedSummary;

    if (summary != null) {
      await Get.toNamed<void>(AppLinks.reader(slug: slug, summaryId: summary.id));
      await _fetch();
    }
  }

  Future<void> listen() async {
    final summary = selectedSummary;

    if (summary != null && summary.hasAudio) {
      await Get.toNamed<void>(AppLinks.audioPlayer(slug: slug, summaryId: summary.id));
      await _fetch();
    }
  }

  Future<void> openRoom() async {
    final shown = book;

    if (shown != null) {
      await LibbiRoomOpening(book: shown).open();
    }
  }

  Future<void> openPlans() async {
    final shown = book;
    await Get.toNamed<void>(Routes.PLANS, arguments: shown == null ? null : PlansOpening(book: shown));
    await _fetch();
  }

  Future<void> openDeepDive() async {
    if (detail.value?.hasDeepDive ?? false) {
      await Get.toNamed<void>(AppLinks.deepDive(slug), arguments: book);
    }
  }

  void openAuthor(AuthorProfile author) => Get.toNamed<void>(AppLinks.author(author.slug));

  void openCategory(BookDetail book) => Get.toNamed<void>(
    Routes.BOOK_LIST,
    arguments: BookListFilter(title: book.book.categoryName ?? '', categoryId: book.categoryId),
  );

  void openRelated(BookOpening other) => Get.toNamed<void>(AppLinks.bookDetail(other.book.slug), arguments: other);

  Future<void> openVerifyEmail() async {
    await Get.toNamed<void>(Routes.VERIFY_EMAIL);
    await auth.refreshUser();
  }

  Future<void> loadComments() async {
    final request = ++_lastCommentRequest;
    areCommentsLoading.value = true;
    commentsError.value = null;

    try {
      final page = await _comments.list(slug);

      if (!isClosed && request == _lastCommentRequest) {
        _commentPage = page;
        comments.assignAll(page.comments);
        commentsTotal.value = page.total;
      }
    } on ApiException catch (error) {
      if (!isClosed && request == _lastCommentRequest) {
        commentsError.value = error.message;
      }
    } finally {
      if (!isClosed && request == _lastCommentRequest) {
        areCommentsLoading.value = false;
      }
    }
  }

  Future<void> _reloadComments() async {
    if (_commentPage != null) {
      await loadComments();
    }
  }

  Future<void> loadMoreComments() async {
    final page = _commentPage;

    if (tab.value != BookTab.comments || page == null || !page.hasMore || areCommentsLoading.value) {
      return;
    }

    final request = ++_lastCommentRequest;
    areCommentsLoading.value = true;

    try {
      final next = await _comments.list(slug, page: page.page + 1);

      if (!isClosed && request == _lastCommentRequest) {
        _commentPage = next;
        final known = {for (final comment in comments) comment.id};
        // New comments move older ones to the next page.
        comments.addAll(next.comments.where((comment) => !known.contains(comment.id)));
      }
    } on ApiException catch (error) {
      if (!isClosed && request == _lastCommentRequest) {
        // Scrolling again would repeat the request at once.
        _commentPage = CommentPage(comments: const [], page: page.page, lastPage: page.page, total: page.total);
        AppToast.error('Komentar gagal dimuat'.tr, message: error.message);
      }
    } finally {
      if (!isClosed && request == _lastCommentRequest) {
        areCommentsLoading.value = false;
      }
    }
  }

  Future<void> writeComment() async {
    if (!canComment) {
      await openVerifyEmail();

      return;
    }

    final sent = await CommentComposer.show(
      slug: slug,
      repository: _comments,
      needsRules: !(auth.user.value?.hasAcceptedCommunityRules ?? false),
    );

    if (sent == null || isClosed) {
      return;
    }

    comments.insert(0, sent);
    commentsTotal.value++;

    if (sent.photos.any((photo) => photo.isPending)) {
      AppToast.success('Komentar terkirim'.tr, message: 'Foto pertamamu tampil setelah disetujui admin.'.tr);
    }

    if (sent.photos.isNotEmpty) {
      // The rules are asked only once.
      await auth.refreshUser();
    }
  }

  /// Changes at once and goes back when the server refuses.
  Future<void> react(BookComment comment, ReactionType type) async {
    final isOn = !comment.hasMine(type);
    _replace(comment.withReaction(type, isOn: isOn));

    try {
      final reactions = await _comments.react(comment.id, type, isOn: isOn);
      _replace(comment.withReactions(reactions));
    } on ApiException catch (error) {
      _replace(comment);

      if (!isClosed) {
        AppToast.error('Reaksi gagal disimpan'.tr, message: error.message);
      }
    }
  }

  /// The newest state of a comment, for pages that show it on their own.
  BookComment latest(BookComment comment) => comments.firstWhereOrNull((item) => item.id == comment.id) ?? comment;

  void _replace(BookComment comment) {
    final index = comments.indexWhere((item) => item.id == comment.id);

    if (!isClosed && index >= 0) {
      comments[index] = comment;
    }
  }

  Future<void> deleteComment(BookComment comment) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Hapus komentar?'.tr,
      message: 'Komentar yang dihapus tidak bisa dikembalikan.'.tr,
      confirmLabel: 'Hapus'.tr,
      isDestructive: true,
    );

    if (isConfirmed) {
      await _change(
        () => _comments.delete(comment.id),
        success: 'Komentar dihapus'.tr,
        failure: 'Komentar gagal dihapus'.tr,
        onDone: () => _removeWhere((item) => item.id == comment.id),
      );
    }
  }

  Future<void> reportComment(BookComment comment, String reason) => _change(
    () => _comments.report(comment.id, reason),
    success: 'Laporan diterima'.tr,
    failure: 'Laporan gagal dikirim'.tr,
  );

  Future<void> blockAuthor(BookComment comment) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Blokir @name?'.trParams({'name': comment.authorName}),
      message: 'Komentarnya tidak akan tampil lagi untuk kamu.'.tr,
      confirmLabel: 'Blokir'.tr,
      isDestructive: true,
    );

    if (isConfirmed) {
      await _change(
        () => _comments.blockAuthor(comment.authorId),
        success: 'Pengguna diblokir'.tr,
        failure: 'Gagal memblokir pengguna'.tr,
        onDone: () {
          _removeWhere((item) => item.authorId == comment.authorId);
          _reloadComments();
        },
      );
    }
  }

  Future<void> _change(
    Future<void> Function() request, {
    required String success,
    required String failure,
    VoidCallback? onDone,
  }) async {
    try {
      await request();

      if (!isClosed) {
        onDone?.call();
        AppToast.success(success);
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        AppToast.error(failure, message: error.message);
      }
    }
  }

  void _removeWhere(bool Function(BookComment comment) test) {
    final before = comments.length;
    comments.removeWhere(test);
    commentsTotal.value -= before - comments.length;
  }
}
