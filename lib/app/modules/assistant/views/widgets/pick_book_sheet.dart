import 'dart:async';

import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../../../data/providers/api_exception.dart';
import '../../../../data/repositories/book_repository.dart';
import '../../../../data/repositories/library_repository.dart';

/// Picks a book from the collection or by a search.
abstract final class PickBookSheet {
  static Future<BookItem?> show({String? title, String? action}) => AppSheet.showTall<BookItem>(
    title: title ?? 'Pilih buku untuk dibahas'.tr,
    builder: (_) => _Picker(action: action ?? 'Diskusi'.tr),
  );
}

class _Picker extends StatefulWidget {
  const _Picker({required this.action});

  final String action;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  static const _shelves = [
    (LibraryShelf.reading, 'Dibaca'),
    (LibraryShelf.saved, 'Disimpan'),
    (LibraryShelf.completed, 'Selesai'),
  ];

  final _text = TextEditingController();
  final _books = BookRepository(Get.find());
  final _library = LibraryRepository(Get.find());
  LibraryShelf _shelf = LibraryShelf.reading;
  Timer? _typing;

  /// Null while it loads.
  List<(BookItem, int?)>? _items;
  String? _error;
  int _request = 0;

  bool get _isSearching => _text.text.trim().length >= 2;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _type(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), _load);
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _items = null;
      _error = null;
    });

    try {
      final items = _isSearching
          ? [for (final book in (await _books.search(_text.text.trim(), isTyping: true)).books) (book, null)]
          : [
              for (final item in (await _library.load(_shelf)).items)
                (item.book, _shelf == LibraryShelf.reading ? item.percent : null),
            ];

      if (mounted && request == _request) {
        setState(() => _items = items);
      }
    } on ApiException catch (exception) {
      if (mounted && request == _request) {
        setState(() => _error = exception.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: AppSearchField(controller: _text, hint: 'Judul atau penulis'.tr, onChanged: _type),
        ),
        if (!_isSearching)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              spacing: 8,
              children: [
                for (final (shelf, label) in _shelves)
                  AppChip(
                    label: label.tr,
                    isSelected: _shelf == shelf,
                    onTap: () {
                      _shelf = shelf;
                      _load();
                    },
                  ),
              ],
            ),
          ),
        Expanded(child: _list()),
      ],
    );
  }

  Widget _list() {
    final items = _items;
    final error = _error;
    final bottom = MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom + 24;

    if (error != null) {
      return SingleChildScrollView(
        child: AppLoadError(message: error, onRetry: _load),
      );
    }

    if (items == null) {
      return ListView(
        padding: EdgeInsets.only(bottom: bottom),
        children: [for (var row = 0; row < 5; row++) const AppBookTileSkeleton(coverWidth: 46)],
      );
    }

    if (items.isEmpty) {
      return SingleChildScrollView(
        child: AppEmptyState(
          icon: Iconsax.book_1,
          title: _isSearching ? 'Buku tidak ditemukan'.tr : 'Belum ada buku di sini'.tr,
          description: _isSearching ? null : 'Cari judulnya di kolom atas.'.tr,
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(bottom: bottom),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final (book, percent) = items[index];

        return AppBookTile(
          book: book,
          coverWidth: 46,
          showsRating: false,
          subtitle: percent == null ? null : '@percent persen'.trParams({'percent': '$percent'}),
          isLast: index == items.length - 1,
          onTap: () => Navigator.of(context).pop(book),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppRadius.fullAll),
            child: Text(
              widget.action,
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onAccent),
            ),
          ),
        );
      },
    );
  }
}
