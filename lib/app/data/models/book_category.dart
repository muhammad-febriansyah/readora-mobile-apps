/// A category that holds at least one published book (`GET /categories`).
class BookCategory {
  const BookCategory({required this.id, required this.name});

  static BookCategory? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }

    final id = json['id'];
    final name = json['name'];

    return id is int && name is String ? BookCategory(id: id, name: name) : null;
  }

  final int id;
  final String name;
}
