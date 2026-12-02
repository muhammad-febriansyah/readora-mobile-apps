import 'dart:ui';

import 'home_data.dart';

/// How a book page was opened. The book is shown while the rest loads, and its
/// cover moves over from the tapped one.
class BookOpening {
  const BookOpening({required this.book, this.heroTag, this.showsComments = false});

  final BookItem book;
  final String? heroTag;
  final bool showsComments;
}

/// One book with everything its page shows (`GET /books/{slug}`).
class BookDetail {
  const BookDetail({
    required this.book,
    required this.color,
    required this.isPremium,
    required this.canReadFull,
    required this.isSaved,
    required this.isLiked,
    required this.likesCount,
    required this.hasDeepDive,
    required this.commentsCount,
    this.rating,
    this.ratingCount = 0,
    this.categoryId,
    this.subCategoryName,
    this.overview,
    this.learningPoints = const [],
    this.targetReaders = const [],
    this.authors = const [],
    this.summaries = const [],
    this.related = const [],
  });

  /// Throws a [FormatException] when the answer is not a book.
  factory BookDetail.fromJson(Map<String, dynamic> json) {
    final book = BookItem.tryParse(json);

    if (book == null) {
      throw const FormatException('The book is incomplete.');
    }

    final rating = json['rating'];
    final ratingCount = json['rating_count'];
    final comments = json['comments_count'];
    final likes = json['likes_count'];
    final category = json['category'];
    final subCategory = json['sub_category'];
    final categoryId = category is Map ? category['id'] : null;
    final subCategoryName = subCategory is Map ? subCategory['name'] : null;
    final overview = json['overview'];

    return BookDetail(
      book: book,
      color: parseHexColor(json['cover_color']),
      isPremium: json['access_level'] != 'free',
      canReadFull: json['can_read_full'] == true,
      isSaved: json['is_saved'] == true,
      isLiked: json['is_liked'] == true,
      likesCount: likes is int ? likes : 0,
      hasDeepDive: json['has_deep_dive'] == true,
      commentsCount: comments is int ? comments : 0,
      rating: rating is num && rating > 0 ? rating.toDouble() : null,
      ratingCount: ratingCount is int ? ratingCount : 0,
      categoryId: categoryId is int ? categoryId : null,
      subCategoryName: subCategoryName is String ? subCategoryName : null,
      overview: overview is String && overview.trim().isNotEmpty ? overview.trim() : null,
      learningPoints: _texts(json['learning_points']),
      targetReaders: _texts(json['target_readers']),
      authors: listOf(json['author_profiles'], AuthorProfile.tryParse),
      summaries: listOf(json['summaries'], DetailSummary.tryParse),
      related: listOf(json['related_books'], BookItem.tryParse),
    );
  }

  final BookItem book;
  final Color color;
  final bool isPremium;
  final bool canReadFull;
  final bool isSaved;
  final bool isLiked;
  final int likesCount;
  final bool hasDeepDive;
  final int commentsCount;
  final double? rating;
  final int ratingCount;
  final int? categoryId;
  final String? subCategoryName;
  final String? overview;
  final List<String> learningPoints;
  final List<String> targetReaders;
  final List<AuthorProfile> authors;

  /// Shortest first.
  final List<DetailSummary> summaries;
  final List<BookItem> related;

  /// The summary the reader is in the middle of, or else the one closest to
  /// five minutes.
  DetailSummary? get suggestedSummary {
    final started = summaries.where((summary) => summary.isStarted).toList();
    final choices = started.isEmpty ? summaries.toList() : started;
    choices.sort((a, b) => (a.minutes - 5).abs().compareTo((b.minutes - 5).abs()));

    return choices.firstOrNull;
  }

  static List<String> _texts(Object? json) => [
    if (json is List)
      for (final item in json)
        if (item is String && item.trim().isNotEmpty) item.trim(),
  ];
}

class AuthorProfile {
  const AuthorProfile({required this.slug, required this.name, this.photoUrl, this.covers = const [], this.bio});

  static AuthorProfile? tryParse(Map<String, dynamic> json) {
    final slug = json['slug'];
    final name = json['name'];
    final photoUrl = json['photo_url'];
    final covers = json['covers'];
    final bio = json['bio'];

    if (slug is! String || name is! String) {
      return null;
    }

    return AuthorProfile(
      slug: slug,
      name: name,
      photoUrl: photoUrl is String ? photoUrl : null,
      covers: covers is List ? covers.whereType<String>().toList() : const [],
      bio: bio is String && bio.trim().isNotEmpty ? bio.trim() : null,
    );
  }

  final String slug;
  final String name;
  final String? photoUrl;

  /// Up to three covers of the author's books, the most popular first.
  final List<String> covers;
  final String? bio;
}

class DetailSummary {
  const DetailSummary({
    required this.id,
    required this.minutes,
    required this.hasAudio,
    this.percent = 0,
    this.isCompleted = false,
  });

  static DetailSummary? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final minutes = json['duration_minutes'];
    final progress = json['progress'];
    final percent = progress is Map ? progress['percent'] : null;

    if (id is! int || minutes is! int) {
      return null;
    }

    return DetailSummary(
      id: id,
      minutes: minutes,
      hasAudio: json['has_audio'] == true,
      percent: percent is num ? percent.round().clamp(0, 100) : 0,
      isCompleted: progress is Map && progress['is_completed'] == true,
    );
  }

  final int id;
  final int minutes;
  final bool hasAudio;
  final int percent;
  final bool isCompleted;

  bool get isStarted => percent > 0 && !isCompleted;
}
