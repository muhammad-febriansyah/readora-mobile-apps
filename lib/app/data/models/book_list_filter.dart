/// Route argument of the book list page: which books it shows.
class BookListFilter {
  const BookListFilter({required this.title, this.categoryId, this.sort, this.access, this.hasAudio = false});

  /// Already translated.
  final String title;
  final int? categoryId;

  /// A `sort` of `GET /books`, such as `popular` or `newest`.
  final String? sort;

  /// `free` or `premium`.
  final String? access;
  final bool hasAudio;
}
