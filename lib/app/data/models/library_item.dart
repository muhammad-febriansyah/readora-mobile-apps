import 'home_data.dart';

/// A book in the collection of the reader.
class LibraryItem {
  const LibraryItem({required this.book, this.summaryId, this.percent = 0, this.isCompleted = false});

  /// Saved and loved books come alone, the others with their progress.
  static LibraryItem? tryParse(Map<String, dynamic> json) {
    final nested = json['book'];

    if (nested is! Map<String, dynamic>) {
      final book = BookItem.tryParse(json);

      return book == null ? null : LibraryItem(book: book);
    }

    final book = BookItem.tryParse(nested);
    final summaryId = json['summary_id'];
    final percent = json['percent'];

    return book == null
        ? null
        : LibraryItem(
            book: book,
            summaryId: summaryId is int ? summaryId : null,
            percent: percent is num ? percent.round().clamp(0, 100) : 0,
            isCompleted: json['is_completed'] == true,
          );
  }

  final BookItem book;
  final int? summaryId;
  final int percent;
  final bool isCompleted;
}

class LibraryPage {
  const LibraryPage({required this.items, required this.page, required this.lastPage, required this.total});

  final List<LibraryItem> items;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}
