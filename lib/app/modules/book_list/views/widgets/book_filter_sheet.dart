import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../controllers/book_list_controller.dart';

/// Sorting, access, and format. Returns nothing when it is closed unchanged.
abstract final class BookFilterSheet {
  static const _sorts = {'popular': 'Populer', 'rating': 'Rating', 'newest': 'Terbaru', 'title': 'Judul A–Z'};

  static String sortLabel(String sort) => (_sorts[sort] ?? 'Populer').tr;

  static Future<BookListOptions?> show(BookListOptions options) => AppSheet.show<BookListOptions>(
    title: 'Urutkan dan saring'.tr,
    builder: (_) => _Form(initial: options),
  );
}

class _Form extends StatefulWidget {
  const _Form({required this.initial});

  final BookListOptions initial;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late String _sort = widget.initial.sort;
  late String? _access = widget.initial.access;
  late bool _hasAudio = widget.initial.hasAudio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Group(
          title: 'Urutkan'.tr,
          children: [
            for (final MapEntry(:key, :value) in BookFilterSheet._sorts.entries)
              AppChip(label: value.tr, isSelected: _sort == key, onTap: () => setState(() => _sort = key)),
          ],
        ),
        _Group(
          title: 'Akses'.tr,
          children: [
            for (final (value, label) in const [(null, 'Semua'), ('free', 'Gratis'), ('premium', 'Anggota')])
              AppChip(label: label.tr, isSelected: _access == value, onTap: () => setState(() => _access = value)),
          ],
        ),
        _Group(
          title: 'Format'.tr,
          children: [
            for (final (value, label) in const [(false, 'Semua'), (true, 'Ada audio')])
              AppChip(label: label.tr, isSelected: _hasAudio == value, onTap: () => setState(() => _hasAudio = value)),
          ],
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Tampilkan buku'.tr,
          size: AppButtonSize.lg,
          onPressed: () =>
              Navigator.of(context).pop(BookListOptions(sort: _sort, access: _access, hasAudio: _hasAudio)),
        ),
        const SizedBox(height: 4),
        AppButton(
          label: 'Atur ulang'.tr,
          variant: AppButtonVariant.ghost,
          onPressed: () => setState(() {
            _sort = 'popular';
            _access = null;
            _hasAudio = false;
          }),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}
