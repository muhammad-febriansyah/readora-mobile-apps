import 'package:get/get.dart';

import '../../data/providers/api_exception.dart';
import '../services/language_service.dart';
import 'app_toast.dart';

/// One page of a list from the API.
class Paged<T> {
  const Paged({required this.items, required this.page, required this.lastPage, required this.total});

  /// Reads the `meta` every paginated answer of the API has.
  factory Paged.fromBody(Map<String, dynamic>? body, List<T> items, {int page = 1}) {
    final meta = body?['meta'];
    int number(String key, int fallback) => meta is Map && meta[key] is int ? meta[key] as int : fallback;

    return Paged(
      items: items,
      page: number('current_page', page),
      lastPage: number('last_page', page),
      total: number('total', items.length),
    );
  }

  final List<T> items;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}

/// A list that grows while it scrolls and reloads when the language changes.
abstract class PagedController<T> extends GetxController {
  /// Null until the first successful load.
  final list = Rxn<Paged<T>>();
  final error = RxnString();
  final isLoadingMore = false.obs;

  Worker? _languageWorker;
  int _request = 0;

  /// Throws an [ApiException].
  Future<Paged<T>> fetch(int page);

  /// What makes two items the same, so a moved item never shows twice.
  Object keyOf(T item);

  /// Other things the page needs, reloaded together with the list.
  Future<void> alsoLoad() async {}

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(Get.find<LanguageService>().current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker?.dispose();
    super.onClose();
  }

  /// Keeps what is on screen unless [isNew], for example after another filter.
  Future<void> load({bool isNew = false}) async {
    error.value = null;
    isLoadingMore.value = false;

    if (isNew) {
      list.value = null;
    }

    final message = await _fetchFirst();

    if (message != null && list.value == null) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final message = await _fetchFirst();

    if (message != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetchFirst() async {
    final request = ++_request;
    isLoadingMore.value = false;

    try {
      final [loaded, _] = await Future.wait<Object?>([fetch(1), alsoLoad()]);

      if (!isClosed && request == _request) {
        list.value = loaded as Paged<T>;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _request ? null : exception.message;
    }
  }

  Future<void> loadMore() async {
    final current = list.value;

    if (current == null || !current.hasMore || isLoadingMore.value) {
      return;
    }

    final request = ++_request;
    isLoadingMore.value = true;

    try {
      final next = await fetch(current.page + 1);

      if (!isClosed && request == _request) {
        final known = {for (final item in current.items) keyOf(item)};
        list.value = Paged(
          items: [...current.items, ...next.items.where((item) => !known.contains(keyOf(item)))],
          page: next.page,
          lastPage: next.lastPage,
          total: next.total,
        );
      }
    } on ApiException catch (exception) {
      if (!isClosed && request == _request) {
        // Scrolling again would repeat the request at once.
        list.value = Paged(items: current.items, page: current.page, lastPage: current.page, total: current.total);
        AppToast.error('Gagal memuat'.tr, message: exception.message);
      }
    } finally {
      if (!isClosed && request == _request) {
        isLoadingMore.value = false;
      }
    }
  }

  void replace(T item) => _change((items) => [for (final old in items) keyOf(old) == keyOf(item) ? item : old], 0);

  void remove(T item) => _change((items) => [...items.where((old) => keyOf(old) != keyOf(item))], -1);

  void _change(List<T> Function(List<T> items) change, int difference) {
    final current = list.value;

    if (current != null) {
      list.value = Paged(
        items: change(current.items),
        page: current.page,
        lastPage: current.lastPage,
        total: current.total + difference,
      );
    }
  }
}
