import 'home_data.dart';

/// A playlist of the reader.
class Playlist {
  const Playlist({required this.id, required this.name, required this.books});

  static Playlist? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];

    return id is int && name is String
        ? Playlist(id: id, name: name, books: listOf(json['books'], BookItem.tryParse))
        : null;
  }

  final int id;
  final String name;
  final List<BookItem> books;
}

/// Books the reader wants to finish, perhaps until a day.
class ReadingPlan {
  const ReadingPlan({required this.id, required this.title, required this.books, this.goal, this.targetDate});

  static ReadingPlan? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final goal = json['goal'];

    return id is int && title is String
        ? ReadingPlan(
            id: id,
            title: title,
            goal: goal is String && goal.trim().isNotEmpty ? goal : null,
            targetDate: DateTime.tryParse('${json['target_date']}'),
            books: listOf(json['books'], (item) {
              final book = BookItem.tryParse(item);

              return book == null ? null : (book: book, isCompleted: item['is_completed'] == true);
            }),
          )
        : null;
  }

  final int id;
  final String title;
  final String? goal;
  final DateTime? targetDate;
  final List<({BookItem book, bool isCompleted})> books;

  int get completedCount => books.where((item) => item.isCompleted).length;

  int get percent => books.isEmpty ? 0 : (completedCount * 100 / books.length).round();

  ReadingPlan copyWith({List<({BookItem book, bool isCompleted})>? books}) =>
      ReadingPlan(id: id, title: title, goal: goal, targetDate: targetDate, books: books ?? this.books);
}
