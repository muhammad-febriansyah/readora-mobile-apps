import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../../../data/models/reading_list.dart';
import '../../../assistant/views/widgets/pick_book_sheet.dart';
import '../../controllers/reading_lists_controller.dart';

/// The small forms of playlists.
abstract final class ListForms {
  static Future<void> createPlaylist(ReadingListsController controller, {BookItem? book}) async {
    final name = await _askName(title: 'Buat playlist'.tr, action: 'Buat playlist'.tr);

    if (name != null) {
      await controller.createPlaylist(name, book: book);
    }
  }

  static Future<void> renamePlaylist(ReadingListsController controller, Playlist playlist) async {
    final name = await _askName(title: 'Ubah nama playlist'.tr, action: 'Simpan'.tr, initial: playlist.name);

    if (name != null && name != playlist.name) {
      await controller.renamePlaylist(playlist, name);
    }
  }

  static Future<String?> _askName({required String title, required String action, String initial = ''}) =>
      AppSheet.show<String>(
        title: title,
        builder: (_) => _NameForm(initial: initial, action: action),
      );

  /// Adds a book to one of the playlists, or to a new one.
  static Future<void> addToPlaylist(BookItem book) async {
    final controller = Get.find<ReadingListsController>();

    if (controller.playlists.value == null) {
      await controller.load();
    }

    final choice = await AppSheet.show<(Playlist?,)>(
      title: 'Tambah ke playlist'.tr,
      builder: (context) => Column(
        children: [
          for (final playlist in controller.playlists.value ?? const <Playlist>[])
            AppMenuTile(
              icon: Iconsax.music_playlist,
              label: playlist.name,
              onTap: () => Navigator.of(context).pop((playlist,)),
            ),
          AppMenuTile(icon: Iconsax.add, label: 'Buat playlist'.tr, onTap: () => Navigator.of(context).pop((null,))),
        ],
      ),
    );

    if (choice case (final playlist?,)) {
      await controller.addToPlaylist(playlist, book);
    } else if (choice != null) {
      await createPlaylist(controller, book: book);
    }
  }
}

class _NameForm extends StatefulWidget {
  const _NameForm({required this.initial, required this.action});

  final String initial;
  final String action;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();

    if (name.isNotEmpty) {
      Navigator.of(context).pop(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppTextField(
          controller: _name,
          label: 'Nama'.tr,
          hint: 'Contoh: Biar fokus'.tr,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _submit(),
        ),
        AppButton(label: widget.action, size: AppButtonSize.lg, onPressed: _submit),
      ],
    );
  }
}

/// Creates or changes a reading plan.
class PlanForm extends StatefulWidget {
  const PlanForm({super.key, required this.controller, this.plan});

  final ReadingListsController controller;
  final ReadingPlan? plan;

  static Future<void> show(ReadingListsController controller, {ReadingPlan? plan}) => AppSheet.showTall<void>(
    title: plan == null ? 'Buat rencana baca'.tr : 'Ubah rencana baca'.tr,
    builder: (_) => PlanForm(controller: controller, plan: plan),
  );

  @override
  State<PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<PlanForm> {
  static const _targets = {7: '1 minggu', 14: '2 minggu', 30: '1 bulan', 90: '3 bulan'};

  late final _title = TextEditingController(text: widget.plan?.title);
  late final _goal = TextEditingController(text: widget.plan?.goal);
  late final _books = [...?widget.plan?.books.map((item) => item.book)];
  late DateTime? _target = widget.plan?.targetDate;
  int? _days;
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _title.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _choose(int? days) => setState(() {
    final today = DateTime.now();
    _days = days;
    _target = days == null ? null : DateTime(today.year, today.month, today.day + days);
  });

  Future<void> _addBook() async {
    final book = await PickBookSheet.show(title: 'Tambah buku'.tr, action: 'Tambah'.tr);

    if (book != null && mounted && _books.every((other) => other.slug != book.slug)) {
      setState(() => _books.add(book));
    }
  }

  Future<void> _save() async {
    final title = _title.text.trim();

    if (title.isEmpty || _books.isEmpty) {
      setState(() => _error = title.isEmpty ? 'Isi nama rencananya.'.tr : 'Tambahkan minimal satu buku.'.tr);

      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final goal = _goal.text.trim();
    final message = await widget.controller.savePlan(
      id: widget.plan?.id,
      title: title,
      goal: goal.isEmpty ? null : goal,
      targetDate: _target,
      books: _books,
    );

    if (!mounted) {
      return;
    }

    if (message == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isSaving = false;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final target = _target;
    final error = _error;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              AppTextField(
                controller: _title,
                label: 'Nama rencana'.tr,
                hint: 'Contoh: Siap jadi pemimpin'.tr,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _goal,
                label: 'Tujuan (boleh kosong)'.tr,
                hint: 'Kenapa kamu membaca buku-buku ini?'.tr,
                maxLines: 2,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 18),
              Text('Target selesai'.tr, style: text.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppChip(label: 'Tanpa target'.tr, isSelected: target == null, onTap: () => _choose(null)),
                  for (final MapEntry(:key, :value) in _targets.entries)
                    AppChip(label: value.tr, isSelected: target != null && _days == key, onTap: () => _choose(key)),
                ],
              ),
              if (target != null) ...[
                const SizedBox(height: 8),
                Text(DateText.longDay(target), style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
              ],
              const SizedBox(height: 18),
              Text('Buku'.tr, style: text.titleSmall),
              for (final (index, book) in _books.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    spacing: 12,
                    children: [
                      AppCover(title: book.title, url: book.coverUrl, width: 36, radius: 6),
                      Expanded(
                        child: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _books.removeAt(index)),
                        tooltip: 'Keluarkan @title'.trParams({'title': book.title}),
                        icon: const Icon(Iconsax.close_circle, size: 20, color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Tambah buku'.tr,
                icon: Iconsax.add,
                variant: AppButtonVariant.outline,
                onPressed: _addBook,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: AppBottomBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(error, style: text.bodySmall?.copyWith(color: AppColors.destructive)),
                  ),
                AppButton(label: 'Simpan rencana'.tr, size: AppButtonSize.lg, isLoading: _isSaving, onPressed: _save),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
