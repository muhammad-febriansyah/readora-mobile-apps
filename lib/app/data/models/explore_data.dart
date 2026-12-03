import 'home_data.dart';

/// Everything on the explore tab (`GET /explore`).
class ExploreData {
  const ExploreData({
    required this.topics,
    required this.popular,
    required this.newest,
    required this.free,
    required this.audio,
    required this.authors,
  });

  factory ExploreData.fromJson(Map<String, dynamic> json) => ExploreData(
    topics: listOf(json['topics'], Topic.tryParse),
    popular: listOf(json['popular'], BookItem.tryParse),
    newest: listOf(json['newest'], BookItem.tryParse),
    free: listOf(json['free'], BookItem.tryParse),
    audio: listOf(json['audio'], BookItem.tryParse),
    authors: listOf(json['authors'], AuthorItem.tryParse),
  );

  /// The largest first.
  final List<Topic> topics;
  final List<BookItem> popular;
  final List<BookItem> newest;
  final List<BookItem> free;
  final List<BookItem> audio;
  final List<AuthorItem> authors;

  bool get isEmpty => topics.isEmpty && popular.isEmpty;
}

class Topic {
  const Topic({required this.id, required this.name, required this.booksCount, this.subTopics = const []});

  static Topic? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final count = json['books_count'];

    return id is int && name is String
        ? Topic(
            id: id,
            name: name,
            booksCount: count is int ? count : 0,
            subTopics: listOf(json['sub_categories'], (item) {
              final id = item['id'];
              final name = item['name'];

              return id is int && name is String ? (id: id, name: name) : null;
            }),
          )
        : null;
  }

  final int id;
  final String name;
  final int booksCount;
  final List<({int id, String name})> subTopics;
}

/// An author in a list.
class AuthorItem {
  const AuthorItem({
    required this.slug,
    required this.name,
    required this.booksCount,
    this.photoUrl,
    this.covers = const [],
    this.bio,
  });

  static AuthorItem? tryParse(Map<String, dynamic> json) {
    final slug = json['slug'];
    final name = json['name'];
    final count = json['books_count'];
    final photoUrl = json['photo_url'];
    final covers = json['covers'];
    final bio = json['bio'];

    return slug is String && name is String
        ? AuthorItem(
            slug: slug,
            name: name,
            booksCount: count is int ? count : 0,
            photoUrl: photoUrl is String ? photoUrl : null,
            covers: covers is List ? covers.whereType<String>().toList() : const [],
            bio: bio is String && bio.trim().isNotEmpty ? bio.trim() : null,
          )
        : null;
  }

  final String slug;
  final String name;
  final int booksCount;
  final String? photoUrl;

  /// Up to three covers of the author's books, the most popular first.
  final List<String> covers;
  final String? bio;
}
