import 'dart:ui';

/// Reads a JSON list, leaving out items that are not complete.
List<T> listOf<T extends Object>(Object? json, T? Function(Map<String, dynamic> item) parse) => [
  if (json is List)
    for (final item in json)
      if (item is Map<String, dynamic>) ?parse(item),
];

/// A color such as `#016040`, or the brand color when it is anything else.
Color parseHexColor(Object? hex) {
  final value = hex is String && hex.length == 7 ? int.tryParse(hex.substring(1), radix: 16) : null;

  return Color(0xFF000000 | (value ?? 0x016040));
}

/// Everything on the home page (`GET /home`).
class HomeData {
  const HomeData({
    required this.hasInterests,
    required this.unreadNotifications,
    required this.featured,
    required this.continueReading,
    required this.banners,
    required this.rows,
    this.popular = const [],
    this.newest = const [],
    this.streak,
    this.membershipPrice,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final unread = json['unread_notifications'];
    final streak = json['streak'];
    final offer = json['membership_offer'];
    final price = offer is Map && offer['currency'] == 'IDR' ? offer['price_from'] : null;

    return HomeData(
      hasInterests: json['has_interests'] == true,
      unreadNotifications: unread is int ? unread : 0,
      featured: listOf(json['featured'], FeaturedBook.tryParse),
      continueReading: listOf(json['continue'], ContinueReading.tryParse),
      banners: listOf(json['banners'], HomeBanner.tryParse),
      rows: listOf(json['rows'], HomeRow.tryParse),
      popular: listOf(json['popular'], BookItem.tryParse),
      newest: listOf(json['newest'], BookItem.tryParse),
      streak: streak is Map<String, dynamic> ? HomeStreak.tryParse(streak) : null,
      membershipPrice: price is int ? price : null,
    );
  }

  final bool hasInterests;
  final int unreadNotifications;
  final List<FeaturedBook> featured;
  final List<ContinueReading> continueReading;
  final List<HomeBanner> banners;
  final List<HomeRow> rows;
  final List<BookItem> popular;
  final List<BookItem> newest;

  /// Null unless a streak is running.
  final HomeStreak? streak;

  /// The cheapest plan in rupiah. Null for members and while nothing is sold.
  final int? membershipPrice;

  bool get isEmpty => featured.isEmpty && continueReading.isEmpty && rows.isEmpty;
}

/// A book in a list (`BookResource`).
class BookItem {
  const BookItem({
    required this.slug,
    required this.title,
    this.id,
    this.coverUrl,
    this.categoryName,
    this.authors = const [],
    this.rating,
    this.ratingCount = 0,
    this.isSaved = false,
  });

  static BookItem? tryParse(Map<String, dynamic> json) {
    final slug = json['slug'];
    final title = json['title'];
    final coverUrl = json['cover_url'];
    final category = json['category'];
    final categoryName = category is Map ? category['name'] : null;

    if (slug is! String || title is! String) {
      return null;
    }

    final id = json['id'];
    final rating = json['rating'];
    final ratingCount = json['rating_count'];

    return BookItem(
      slug: slug,
      title: title,
      id: id is int ? id : null,
      rating: rating is num && rating > 0 ? rating.toDouble() : null,
      ratingCount: ratingCount is int ? ratingCount : 0,
      isSaved: json['is_saved'] == true,
      coverUrl: coverUrl is String ? coverUrl : null,
      categoryName: categoryName is String ? categoryName : null,
      authors: listOf(json['authors'], (author) {
        final name = author['name'];

        return name is String ? name : null;
      }),
    );
  }

  final String slug;
  final String title;

  /// Null where the API leaves it out.
  final int? id;
  final String? coverUrl;
  final String? categoryName;
  final List<String> authors;
  final double? rating;
  final int ratingCount;

  /// Only known in lists that a signed-in reader loads from `/books`.
  final bool isSaved;

  String get authorLine => authors.join(', ');
}

/// One length of a summary.
class SummaryOption {
  const SummaryOption({required this.id, required this.minutes, required this.hasAudio});

  static SummaryOption? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final minutes = json['duration_minutes'];

    return id is int && minutes is int
        ? SummaryOption(id: id, minutes: minutes, hasAudio: json['has_audio'] == true)
        : null;
  }

  final int id;
  final int minutes;
  final bool hasAudio;
}

/// A book in the carousel, with its main cover color and what can be opened.
class FeaturedBook {
  const FeaturedBook({required this.book, required this.color, required this.canReadFull, required this.summaries});

  /// The length the home page offers when there is a choice.
  static const _preferredMinutes = 5;

  static FeaturedBook? tryParse(Map<String, dynamic> json) {
    final book = BookItem.tryParse(json);

    if (book == null) {
      return null;
    }

    return FeaturedBook(
      book: book,
      color: parseHexColor(json['cover_color']),
      canReadFull: json['can_read_full'] == true,
      summaries: listOf(json['summaries'], SummaryOption.tryParse),
    );
  }

  final BookItem book;
  final Color color;
  final bool canReadFull;
  final List<SummaryOption> summaries;

  SummaryOption? get reading => _closest(summaries);

  SummaryOption? get audio => _closest(summaries.where((summary) => summary.hasAudio));

  static SummaryOption? _closest(Iterable<SummaryOption> options) {
    final sorted = options.toList()
      ..sort((a, b) => (a.minutes - _preferredMinutes).abs().compareTo((b.minutes - _preferredMinutes).abs()));

    return sorted.firstOrNull;
  }
}

/// A summary the reader has started.
class ContinueReading {
  const ContinueReading({required this.book, required this.summaryId, required this.minutes, required this.percent});

  static ContinueReading? tryParse(Map<String, dynamic> json) {
    final bookJson = json['book'];
    final book = bookJson is Map<String, dynamic> ? BookItem.tryParse(bookJson) : null;
    final summaryId = json['summary_id'];
    final minutes = json['duration_minutes'];
    final percent = json['percent'];

    if (book == null || summaryId is! int || minutes is! int || percent is! num) {
      return null;
    }

    return ContinueReading(book: book, summaryId: summaryId, minutes: minutes, percent: percent.round().clamp(0, 100));
  }

  final BookItem book;
  final int summaryId;
  final int minutes;
  final int percent;

  /// Never zero, because the summary is not finished.
  int get minutesLeft => (minutes * (100 - percent) / 100).ceil().clamp(1, minutes < 1 ? 1 : minutes);
}

class HomeBanner {
  const HomeBanner({required this.title, this.body, this.imageUrl, this.linkUrl});

  static HomeBanner? tryParse(Map<String, dynamic> json) {
    final title = json['title'];
    final body = json['body'];
    final imageUrl = json['image_url'];
    final linkUrl = json['link_url'];

    if (title is! String) {
      return null;
    }

    return HomeBanner(
      title: title,
      body: body is String ? body : null,
      imageUrl: imageUrl is String ? imageUrl : null,
      linkUrl: linkUrl is String ? linkUrl : null,
    );
  }

  final String title;
  final String? body;
  final String? imageUrl;
  final String? linkUrl;

  /// Null unless the banner leads to a book page of the web app.
  String? get bookSlug {
    final segments = Uri.tryParse(linkUrl ?? '')?.pathSegments ?? const <String>[];
    final index = segments.lastIndexOf('books');

    return index >= 0 && index + 1 < segments.length && segments[index + 1].isNotEmpty ? segments[index + 1] : null;
  }
}

/// Days of reading in a row.
class HomeStreak {
  const HomeStreak({required this.currentDays, required this.isDoneToday, required this.days});

  static HomeStreak? tryParse(Map<String, dynamic> json) {
    final currentDays = json['current_days'];

    if (currentDays is! int || currentDays < 1) {
      return null;
    }

    return HomeStreak(
      currentDays: currentDays,
      isDoneToday: json['is_done_today'] == true,
      days: listOf(json['days'], (day) {
        final weekday = day['weekday'];

        return weekday is int && weekday >= DateTime.monday && weekday <= DateTime.sunday
            ? (weekday: weekday, isDone: day['is_done'] == true)
            : null;
      }),
    );
  }

  final int currentDays;
  final bool isDoneToday;

  /// The last seven days, today last.
  final List<({int weekday, bool isDone})> days;
}

/// The books of one of the reader's interests.
class HomeRow {
  const HomeRow({required this.books, required this.categoryId, required this.categoryName});

  static HomeRow? tryParse(Map<String, dynamic> json) {
    final category = json['category'];
    final id = category is Map ? category['id'] : null;
    final name = category is Map ? category['name'] : null;
    final books = listOf(json['books'], BookItem.tryParse);

    return books.isNotEmpty && id is int && name is String
        ? HomeRow(books: books, categoryId: id, categoryName: name)
        : null;
  }

  final List<BookItem> books;
  final int categoryId;
  final String categoryName;
}
