import 'home_data.dart';

class CommentPhoto {
  const CommentPhoto({
    required this.id,
    required this.url,
    required this.width,
    required this.height,
    required this.isPending,
  });

  static CommentPhoto? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final url = json['url'];
    final width = json['width'];
    final height = json['height'];

    return id is int && url is String && width is int && height is int && width > 0 && height > 0
        ? CommentPhoto(id: id, url: url, width: width, height: height, isPending: json['is_pending'] == true)
        : null;
  }

  final int id;
  final String url;
  final int width;
  final int height;

  /// Only its author sees it until an admin approves it.
  final bool isPending;
}

/// The reactions the server knows.
enum ReactionType {
  love('❤️'),
  adore('😍'),
  clap('👏'),
  moved('🥹'),
  fire('🔥'),
  idea('💡');

  const ReactionType(this.emoji);

  final String emoji;
}

class CommentReaction {
  const CommentReaction({required this.type, required this.count, required this.isMine});

  static CommentReaction? tryParse(Map<String, dynamic> json) {
    final type = ReactionType.values.asNameMap()[json['type']];
    final count = json['count'];

    return type != null && count is int && count > 0
        ? CommentReaction(type: type, count: count, isMine: json['is_mine'] == true)
        : null;
  }

  final ReactionType type;
  final int count;
  final bool isMine;
}

/// A reader's comment on a book.
class BookComment {
  const BookComment({
    required this.id,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.isMine,
    this.authorAvatarUrl,
    this.createdAt,
    this.photos = const [],
    this.reactions = const [],
  });

  static BookComment? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final body = json['body'];
    final author = json['author'];
    final authorId = author is Map ? author['id'] : null;
    final authorName = author is Map ? author['name'] : null;
    final avatarUrl = author is Map ? author['avatar_url'] : null;
    final createdAt = json['created_at'];

    if (id is! int || body is! String || authorId is! int || authorName is! String) {
      return null;
    }

    return BookComment(
      id: id,
      body: body,
      authorId: authorId,
      authorName: authorName,
      isMine: json['is_mine'] == true,
      authorAvatarUrl: avatarUrl is String ? avatarUrl : null,
      createdAt: createdAt is String ? DateTime.tryParse(createdAt)?.toLocal() : null,
      photos: listOf(json['photos'], CommentPhoto.tryParse),
      reactions: listOf(json['reactions'], CommentReaction.tryParse),
    );
  }

  final int id;
  final String body;
  final int authorId;
  final String authorName;
  final bool isMine;
  final String? authorAvatarUrl;
  final DateTime? createdAt;
  final List<CommentPhoto> photos;

  /// The most used first.
  final List<CommentReaction> reactions;

  bool hasMine(ReactionType type) => reactions.any((reaction) => reaction.type == type && reaction.isMine);

  BookComment withReactions(List<CommentReaction> reactions) => BookComment(
    id: id,
    body: body,
    authorId: authorId,
    authorName: authorName,
    isMine: isMine,
    authorAvatarUrl: authorAvatarUrl,
    createdAt: createdAt,
    photos: photos,
    reactions: reactions,
  );

  /// The comment as it looks right after a tap, before the server answered.
  BookComment withReaction(ReactionType type, {required bool isOn}) {
    final changed = [
      for (final reaction in reactions)
        if (reaction.type != type)
          reaction
        else if (reaction.count + (isOn ? 1 : -1) > 0)
          CommentReaction(type: type, count: reaction.count + (isOn ? 1 : -1), isMine: isOn),
      if (isOn && reactions.every((reaction) => reaction.type != type))
        CommentReaction(type: type, count: 1, isMine: true),
    ];

    return withReactions(changed);
  }
}

class CommentPage {
  const CommentPage({required this.comments, required this.page, required this.lastPage, required this.total});

  final List<BookComment> comments;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}
