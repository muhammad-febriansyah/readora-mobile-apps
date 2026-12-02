import 'dart:math' as math;

import 'package:get/get.dart' show Get, Inst;
import 'package:material_ui/material_ui.dart';

import '../../data/models/home_data.dart';
import '../../data/providers/api_exception.dart';
import '../../data/repositories/book_repository.dart';
import 'app_cover.dart';

/// Popular book covers fanned across the top of the sign-in and onboarding
/// pages. Shows soft blocks while they load or when the catalog cannot be reached.
class AppCoverFan extends StatefulWidget {
  const AppCoverFan({super.key, this.isCompact = false});

  /// Leaves out the lower row, so the fan takes about 230 dp on a 402 dp screen.
  final bool isCompact;

  /// Loaded once per app start; every page shows the same books.
  static Future<List<BookItem>>? _books;

  /// The popular books with a cover, empty when the catalog cannot be reached.
  static Future<List<BookItem>> popularBooks() => _books ??= _load();

  static Future<List<BookItem>> _load() async {
    try {
      final page = await BookRepository(Get.find()).list(sort: 'popular');

      return [
        for (final book in page.items)
          if (book.coverUrl != null) book,
      ];
    } on ApiException catch (_) {
      // Tried again on the next start.
      _books = null;

      return const [];
    }
  }

  @override
  State<AppCoverFan> createState() => _AppCoverFanState();
}

class _AppCoverFanState extends State<AppCoverFan> {
  /// Left, top, width, and turn in degrees, laid out for a 402 dp wide screen.
  /// The middle cover is last, so it lies on top.
  static const _spots = [
    (-14.0, 70.0, 96.0, -10.0),
    (336.0, 78.0, 96.0, 11.0),
    (30.0, 190.0, 90.0, -6.0),
    (290.0, 196.0, 90.0, 7.0),
    (74.0, 24.0, 104.0, -4.0),
    (254.0, 30.0, 104.0, 5.0),
    (148.0, 10.0, 118.0, 0.0),
  ];

  static const _placeholders = [
    Color(0xFF3F9271),
    Color(0xFF8FC3AC),
    Color(0xFF2E6B54),
    Color(0xFFCFE6DB),
    Color(0xFF5BA585),
    Color(0xFF1E5C44),
    Color(0xFFE6F2ED),
  ];

  /// The two covers of the lower row.
  static const _lowerRow = {2, 3};

  late final Future<List<BookItem>> _books = AppCoverFan.popularBooks();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / 402;

          return FutureBuilder<List<BookItem>>(
            future: _books,
            builder: (context, snapshot) {
              final books = snapshot.data ?? const <BookItem>[];

              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final (index, (left, top, width, turn)) in _spots.indexed)
                    if (!widget.isCompact || !_lowerRow.contains(index))
                      Positioned(
                        left: left * scale,
                        top: top * scale,
                        child: Transform.rotate(
                          angle: turn * math.pi / 180,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x8A000000),
                                  blurRadius: 30,
                                  offset: Offset(0, 16),
                                  spreadRadius: -14,
                                ),
                              ],
                            ),
                            child: AppCover(
                              title: index < books.length ? books[index].title : '',
                              url: index < books.length ? books[index].coverUrl : null,
                              width: width * scale,
                              color: _placeholders[index],
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
