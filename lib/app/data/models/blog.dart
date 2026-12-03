/// A blog post in a list (`GET /blog`).
class BlogPost {
  const BlogPost({
    required this.slug,
    required this.title,
    required this.readingMinutes,
    this.excerpt,
    this.coverUrl,
    this.publishedAt,
  });

  static BlogPost? tryParse(Map<String, dynamic> json) {
    final slug = json['slug'];
    final title = json['title'];
    final excerpt = json['excerpt'];
    final cover = json['cover_url'];
    final minutes = json['reading_minutes'];

    return slug is String && title is String
        ? BlogPost(
            slug: slug,
            title: title,
            readingMinutes: minutes is int && minutes > 0 ? minutes : 1,
            excerpt: excerpt is String && excerpt.trim().isNotEmpty ? excerpt.trim() : null,
            coverUrl: cover is String && cover.isNotEmpty ? cover : null,
            publishedAt: DateTime.tryParse('${json['published_at']}')?.toLocal(),
          )
        : null;
  }

  final String slug;
  final String title;
  final int readingMinutes;
  final String? excerpt;

  /// As sent by the API.
  final String? coverUrl;
  final DateTime? publishedAt;
}

/// A blog post with its text (`GET /blog/{slug}`).
class BlogArticle {
  const BlogArticle({required this.post, required this.html});

  static BlogArticle? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }

    final post = BlogPost.tryParse(json);
    final html = json['body'];

    return post != null && html is String ? BlogArticle(post: post, html: html) : null;
  }

  final BlogPost post;
  final String html;
}
