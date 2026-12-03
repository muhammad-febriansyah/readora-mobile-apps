import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/app_preferences.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/home_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/book_repository.dart';

/// Finds books while the reader types. Used by the search sheet and page.
class SearchController extends GetxController {
  SearchController(this._repository, this._preferences);

  static const _minimumLength = 2;
  static const _maximumLength = 100;
  static const _typingPause = Duration(milliseconds: 350);
  static const _recentLimit = 8;

  final BookRepository _repository;
  final AppPreferences _preferences;

  final text = TextEditingController();
  final focus = FocusNode();

  /// What the results belong to. Empty shows recent searches and suggestions.
  final query = ''.obs;
  final books = <BookItem>[].obs;
  final total = 0.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final recent = <String>[].obs;

  /// Null unless the first page could not be loaded.
  final error = RxnString();

  Timer? _pause;
  int _lastRequest = 0;
  BookPage? _page;

  /// The last text that counts as a real search in the report of the admin.
  String? _recorded;

  @override
  void onInit() {
    super.onInit();
    recent.assignAll(_preferences.recentSearches);
  }

  @override
  void onClose() {
    _pause?.cancel();
    text.dispose();
    focus.dispose();
    super.onClose();
  }

  void onTyping(String value) {
    _pause?.cancel();
    final term = _clean(value);

    if (term.length < _minimumLength) {
      _reset();

      return;
    }

    // The text can change without changing the term, for example by a space.
    if (term != query.value) {
      _pause = Timer(_typingPause, () => _search(term, isTyping: true));
    }
  }

  void submit(String value) {
    _pause?.cancel();
    final term = _clean(value);

    if (term.length >= _minimumLength) {
      _remember(term);
      _recorded = term;
      _search(term);
    }
  }

  void useRecent(String term) {
    text.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    focus.unfocus();
    submit(term);
  }

  void clear() {
    _pause?.cancel();
    text.clear();
    _reset();
    focus.requestFocus();
  }

  void retry() => _search(query.value, isTyping: _recorded != query.value);

  /// Opening a result makes the typed text a real search.
  void recordOpen() {
    final term = query.value;

    if (term.isEmpty) {
      return;
    }

    _remember(term);

    if (_recorded != term) {
      _recorded = term;
      unawaited(_repository.search(term).then((_) {}, onError: (_) {}));
    }
  }

  void forget(String term) {
    recent.remove(term);
    _preferences.saveRecentSearches(recent.toList());
  }

  void forgetAll() {
    recent.clear();
    _preferences.saveRecentSearches(const []);
  }

  Future<void> loadMore() async {
    final page = _page;

    if (page == null || !page.hasMore || isLoading.value || isLoadingMore.value) {
      return;
    }

    final request = _lastRequest;
    isLoadingMore.value = true;

    try {
      final next = await _repository.search(query.value, page: page.page + 1);

      if (!isClosed && request == _lastRequest) {
        _page = next;
        books.addAll(next.books);
      }
    } on ApiException catch (exception) {
      if (!isClosed && request == _lastRequest) {
        // Scrolling again would repeat the request at once.
        _page = BookPage(books: page.books, page: page.page, lastPage: page.page, total: page.total);
        AppToast.error('Pencarian gagal'.tr, message: exception.message);
      }
    } finally {
      if (!isClosed) {
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> _search(String term, {bool isTyping = false}) async {
    final request = ++_lastRequest;
    query.value = term;
    isLoading.value = true;
    error.value = null;

    try {
      final page = await _repository.search(term, isTyping: isTyping);

      // An older answer may arrive after a newer one.
      if (!isClosed && request == _lastRequest) {
        _page = page;
        books.assignAll(page.books);
        total.value = page.total;
      }
    } on ApiException catch (exception) {
      if (!isClosed && request == _lastRequest) {
        _page = null;
        books.clear();
        error.value = exception.message;
      }
    } finally {
      if (!isClosed && request == _lastRequest) {
        isLoading.value = false;
      }
    }
  }

  void _reset() {
    _lastRequest++;
    _page = null;
    query.value = '';
    books.clear();
    error.value = null;
    isLoading.value = false;
  }

  void _remember(String term) {
    final lower = term.toLowerCase();
    recent.assignAll([term, ...recent.where((item) => item.toLowerCase() != lower)].take(_recentLimit).toList());
    _preferences.saveRecentSearches(recent.toList());
  }

  static String _clean(String value) {
    final term = value.trim().replaceAll(RegExp(r'\s+'), ' ');

    return term.length <= _maximumLength ? term : term.substring(0, _maximumLength);
  }
}
