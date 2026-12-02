import 'dart:async';

import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/paged_controller.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/explore_data.dart';
import '../../../../data/repositories/catalog_repository.dart';
import 'author_avatar.dart';

/// Every author, with a search. Returns the chosen one.
abstract final class AuthorsSheet {
  static Future<AuthorItem?> show() =>
      AppSheet.showTall<AuthorItem>(title: 'Semua penulis'.tr, builder: (_) => const _Authors());
}

class _AuthorsController extends PagedController<AuthorItem> {
  _AuthorsController(this._repository);

  final CatalogRepository _repository;
  String search = '';
  Timer? _typing;

  @override
  void onClose() {
    _typing?.cancel();
    super.onClose();
  }

  void type(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () {
      if (search != text.trim()) {
        search = text.trim();
        load(isNew: true);
      }
    });
  }

  @override
  Future<Paged<AuthorItem>> fetch(int page) => _repository.authors(search: search, page: page);

  @override
  Object keyOf(AuthorItem item) => item.slug;
}

class _Authors extends StatefulWidget {
  const _Authors();

  @override
  State<_Authors> createState() => _AuthorsState();
}

class _AuthorsState extends State<_Authors> {
  final _tag = UniqueKey().toString();
  final _text = TextEditingController();
  late final _controller = Get.put(_AuthorsController(CatalogRepository(Get.find())), tag: _tag);

  @override
  void dispose() {
    _text.dispose();
    Get.delete<_AuthorsController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: AppSearchField(controller: _text, hint: 'Nama penulis'.tr, onChanged: _controller.type),
        ),
        Expanded(child: Obx(() => _list(context))),
      ],
    );
  }

  Widget _list(BuildContext context) {
    final list = _controller.list.value;
    final error = _controller.error.value;
    final bottom = MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom + 24;

    // Scrolls, so large text on a short phone never cuts the message off.
    if (list == null && error != null) {
      return SingleChildScrollView(
        child: AppLoadError(message: error, onRetry: _controller.load),
      );
    }

    if (list == null) {
      return const Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: EdgeInsets.only(top: 24), child: AppLoadingMore()),
      );
    }

    if (list.items.isEmpty) {
      return SingleChildScrollView(
        child: AppEmptyState(icon: Iconsax.user, title: 'Penulis tidak ditemukan'.tr),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 400) {
          _controller.loadMore();
        }

        return false;
      },
      child: ListView.builder(
        padding: EdgeInsets.only(bottom: bottom),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: list.items.length + (_controller.isLoadingMore.value ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == list.items.length) {
            return const AppLoadingMore();
          }

          final author = list.items[index];
          final text = Theme.of(context).textTheme;

          return InkWell(
            onTap: () => Navigator.of(context).pop(author),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                spacing: 14,
                children: [
                  AuthorAvatar(
                    name: author.name,
                    photoUrl: author.photoUrl,
                    covers: author.covers,
                    position: index,
                    size: 48,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(author.name, style: text.titleSmall),
                        Text(
                          '@count buku'.trParams({'count': '${author.booksCount}'}),
                          style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
