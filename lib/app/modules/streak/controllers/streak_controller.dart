import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/reading_activity.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/activity_repository.dart';
import '../../../routes/app_links.dart';

enum ActivityTab { history, week, month, habits }

/// The reading activity: what was read, how long, and on which days.
class StreakController extends GetxController {
  StreakController(this._repository, this._language);

  final ActivityRepository _repository;
  final LanguageService _language;
  late final Worker _languageWorker;

  final tab = ActivityTab.history.obs;
  final error = RxnString();

  final history = Rxn<ActivityHistory>();
  final isLoadingMore = false.obs;

  final week = Rxn<ActivityWeek>();

  /// The bar that shows its number. Null until a week was loaded.
  final selectedBar = RxnInt();

  late final Rx<DateTime> shownMonth;
  final month = Rxn<ActivityMonth>();
  final selectedDay = RxnInt();
  final day = Rxn<ActivityDay>();

  DateTime? _dayMonth;

  /// The last 30 days by topic and hour. Null until loaded.
  final habits = Rxn<ActivityHabits>();

  int _historyRequest = 0;
  int _weekRequest = 0;
  int _monthRequest = 0;
  int _dayRequest = 0;
  int _habitsRequest = 0;

  DateTime get _thisMonth => DateTime(DateTime.now().year, DateTime.now().month);

  bool get canGoForward => shownMonth.value.isBefore(_thisMonth);

  /// The week ends today unless the reader went back.
  DateTime? _weekEnd;

  bool get canGoToNextWeek => _weekEnd != null;

  bool get _hasContent => switch (tab.value) {
    ActivityTab.history => history.value != null,
    ActivityTab.week => week.value != null,
    ActivityTab.month => month.value != null,
    ActivityTab.habits => habits.value != null,
  };

  @override
  void onInit() {
    super.onInit();
    shownMonth = _thisMonth.obs;
    _languageWorker = ever(_language.current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    super.onClose();
  }

  void show(ActivityTab value) {
    tab.value = value;
    load();
  }

  Future<void> load() async {
    error.value = null;
    final asked = tab.value;
    final message = await _fetch();

    if (message != null && !isClosed && asked == tab.value && !_hasContent) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final message = await _fetch();

    if (message != null) {
      AppToast.error('Aktivitas gagal dimuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetch() => switch (tab.value) {
    ActivityTab.history => _fetchHistory(),
    ActivityTab.week => _fetchWeek(),
    ActivityTab.month => _fetchMonth(),
    ActivityTab.habits => _fetchHabits(),
  };

  Future<String?> _fetchHistory() async {
    final request = ++_historyRequest;

    return _guard(() async {
      final loaded = await _repository.history();

      if (!isClosed && request == _historyRequest) {
        history.value = loaded;
      }
    });
  }

  Future<void> loadMore() async {
    final current = history.value;

    if (tab.value != ActivityTab.history || current == null || !current.hasMore || isLoadingMore.value) {
      return;
    }

    final request = ++_historyRequest;
    isLoadingMore.value = true;

    final message = await _guard(() async {
      final next = await _repository.history(page: current.page + 1);

      if (!isClosed && request == _historyRequest) {
        final known = {for (final item in current.items) item.id};
        history.value = ActivityHistory(
          items: [...current.items, ...next.items.where((item) => !known.contains(item.id))],
          totals: {...current.totals, ...next.totals},
          page: next.page,
          lastPage: next.lastPage,
        );
      }
    });

    if (isClosed) {
      return;
    }

    isLoadingMore.value = false;

    if (message != null && request == _historyRequest) {
      // Scrolling again would repeat the request at once.
      history.value = ActivityHistory(
        items: current.items,
        totals: current.totals,
        page: current.page,
        lastPage: current.page,
      );
      AppToast.error('Aktivitas gagal dimuat'.tr, message: message);
    }
  }

  Future<String?> _fetchWeek() async {
    final request = ++_weekRequest;

    return _guard(() async {
      final loaded = await _repository.week(end: _weekEnd);

      if (!isClosed && request == _weekRequest) {
        final isSameWeek = week.value?.start == loaded.start && selectedBar.value != null;
        week.value = loaded;

        if (isSameWeek) {
          return;
        }

        // The longest day speaks first.
        final longest = loaded.seconds.fold(0, (best, value) => value > best ? value : best);
        selectedBar.value = longest == 0 ? null : loaded.seconds.lastIndexOf(longest);
      }
    });
  }

  Future<void> moveWeek(int weeks) async {
    final today = DateTime.now();
    final end = _weekEnd ?? today;
    final target = DateTime(end.year, end.month, end.day + 7 * weeks);
    final before = _weekEnd;
    _weekEnd = target.isBefore(DateTime(today.year, today.month, today.day)) ? target : null;
    final message = await _fetchWeek();

    if (message != null) {
      _weekEnd = before;
      AppToast.error('Aktivitas gagal dimuat'.tr, message: message);
    }
  }

  Future<String?> _fetchMonth() async {
    final request = ++_monthRequest;
    final target = shownMonth.value;

    return _guard(() async {
      final loaded = await _repository.month(target);

      if (!isClosed && request == _monthRequest) {
        final isSameMonth = month.value?.month == loaded.month && selectedDay.value != null;
        month.value = loaded;

        if (isSameMonth) {
          selectDay(selectedDay.value);

          return;
        }

        final today = DateTime.now();
        final isThisMonth = target == _thisMonth;
        selectDay(isThisMonth ? today.day : loaded.seconds.keys.fold<int?>(null, (a, b) => a == null || b > a ? b : a));
      }
    });
  }

  Future<void> moveMonth(int months) async {
    final before = shownMonth.value;
    final target = DateTime(before.year, before.month + months);

    if (target.isAfter(_thisMonth)) {
      return;
    }

    shownMonth.value = target;
    final message = await _fetchMonth();

    if (message != null) {
      shownMonth.value = before;
      AppToast.error('Aktivitas gagal dimuat'.tr, message: message);
    }
  }

  Future<String?> _fetchHabits() async {
    final request = ++_habitsRequest;

    return _guard(() async {
      final loaded = await _repository.habits();

      if (!isClosed && request == _habitsRequest) {
        habits.value = loaded;
      }
    });
  }

  /// Null selects nothing.
  Future<void> selectDay(int? value) async {
    final request = ++_dayRequest;
    final shown = month.value;

    // The same day again keeps its books on screen while they reload.
    if (value != selectedDay.value || shown?.month != _dayMonth) {
      day.value = null;
    }

    selectedDay.value = value;
    _dayMonth = shown?.month;

    if (value == null || shown == null || (shown.seconds[value] ?? 0) == 0) {
      day.value = null;

      return;
    }

    await _guard(() async {
      final loaded = await _repository.day(DateTime(shown.month.year, shown.month.month, value));

      if (!isClosed && request == _dayRequest) {
        day.value = loaded;
      }
    });
  }

  /// Back to the page where the reader stopped. Finished books open their own page.
  Future<void> open(ActivityItem item) async {
    if (item.isCompleted) {
      await Get.toNamed<void>(AppLinks.bookDetail(item.book.slug), arguments: BookOpening(book: item.book));
    } else if (item.isListening) {
      await Get.toNamed<void>(AppLinks.audioPlayer(slug: item.book.slug, summaryId: item.summaryId));
    } else {
      await Get.toNamed<void>(AppLinks.reader(slug: item.book.slug, summaryId: item.summaryId));
    }

    await _fetch();
  }

  Future<void> deleteAll() async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Hapus riwayat baca?'.tr,
      message: 'Riwayat dan grafiknya hilang dan tidak bisa dikembalikan. Posisi bacaan dan streak tetap ada.'.tr,
      confirmLabel: 'Hapus riwayat'.tr,
      isDestructive: true,
    );

    if (!isConfirmed) {
      return;
    }

    final message = await _guard(_repository.deleteAll);

    if (message != null) {
      AppToast.error('Riwayat gagal dihapus'.tr, message: message);

      return;
    }

    AppToast.success('Riwayat dihapus'.tr);
    history.value = null;
    week.value = null;
    month.value = null;
    habits.value = null;
    await load();
  }

  Future<String?> _guard(Future<void> Function() request) async {
    try {
      await request();

      return null;
    } on ApiException catch (exception) {
      return exception.message;
    }
  }
}
