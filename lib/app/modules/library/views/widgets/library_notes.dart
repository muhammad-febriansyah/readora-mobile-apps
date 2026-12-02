import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/annotation.dart';
import '../../controllers/annotations_controller.dart';

/// Notes, highlights, and today's flashcards.
class LibraryNotes extends StatelessWidget {
  const LibraryNotes({super.key, required this.controller});

  final AnnotationsController controller;

  @override
  Widget build(BuildContext context) {
    return AppPageCard(
      minHeight: 360,
      child: Obx(() {
        final list = controller.list.value;
        final error = controller.error.value;

        if (list == null) {
          return error == null
              ? Semantics(
                  label: 'Memuat catatan'.tr,
                  child: const Column(
                    spacing: 10,
                    children: [
                      AppSkeleton(width: double.infinity, height: 76, radius: 18),
                      AppSkeleton(width: double.infinity, height: 96, radius: AppRadius.lg),
                      AppSkeleton(width: double.infinity, height: 96, radius: AppRadius.lg),
                    ],
                  ),
                )
              : AppLoadError(message: error, onRetry: controller.load);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (controller.dueCards.value > 0)
              _Flashcards(count: controller.dueCards.value, onTap: controller.openFlashcards),
            if (list.items.isEmpty)
              AppEmptyState(
                icon: Iconsax.note_1,
                title: 'Belum ada catatan'.tr,
                description: 'Simpan jawaban Libbi, atau tulis catatan dari halaman buku.'.tr,
              ),
            for (final item in list.items) _Note(item: item, controller: controller),
            if (controller.isLoadingMore.value) const AppLoadingMore(),
          ],
        );
      }),
    );
  }
}

class _Flashcards extends StatelessWidget {
  const _Flashcards({required this.count, required this.onTap});

  static const _ink = Color(0xFF4C1D95);

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: const Color(0xFFEDE9FE),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                spacing: 14,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Iconsax.card, size: 22, color: _ink),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@count flashcard hari ini'.trParams({'count': '$count'}),
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: _ink),
                        ),
                        Text(
                          'Ulangi sebentar supaya tidak lupa'.tr,
                          style: GoogleFonts.poppins(fontSize: 12, color: _ink),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Iconsax.arrow_right_3, size: 16, color: _ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.item, required this.controller});

  final Annotation item;
  final AnnotationsController controller;

  Color get _color => switch (item) {
    Annotation(isFromLibbi: true) => AppColors.accent,
    Annotation(isNote: true) => AppColors.heat.first,
    Annotation(color: 'green') => const Color(0xFFDDF3E4),
    Annotation(color: 'blue') => const Color(0xFFDDEBFC),
    Annotation(color: 'pink') => const Color(0xFFFDE7E0),
    _ => const Color(0xFFFDF3CF),
  };

  Future<void> _openMenu() async {
    final action = await AppSheet.show<VoidCallback>(
      title: item.book.title,
      builder: (context) {
        AppMenuTile tile(IconData icon, String label, VoidCallback action, {bool isDestructive = false}) => AppMenuTile(
          icon: icon,
          label: label,
          isDestructive: isDestructive,
          onTap: () => Navigator.of(context).pop(action),
        );

        return Column(
          children: [
            tile(Iconsax.book_1, 'Buka di buku'.tr, () => controller.open(item)),
            if (item.isNote) tile(Iconsax.edit_2, 'Ubah catatan'.tr, () => _edit(item)),
            tile(Iconsax.card, 'Jadikan flashcard'.tr, () => _makeFlashcard(item)),
            tile(Iconsax.trash, 'Hapus'.tr, () => controller.delete(item), isDestructive: true),
          ],
        );
      },
    );

    action?.call();
  }

  Future<void> _edit(Annotation note) => AppSheet.show<void>(
    title: 'Ubah catatan'.tr,
    builder: (context) => AppTextForm(
      fields: [('Catatan'.tr, note.text, 5000)],
      action: 'Simpan'.tr,
      onSubmit: (values) => controller.edit(note, values.single),
    ),
  );

  Future<void> _makeFlashcard(Annotation source) => AppSheet.show<void>(
    title: 'Jadikan flashcard'.tr,
    builder: (context) => AppTextForm(
      fields: [('Pertanyaan di depan'.tr, '', 1000), ('Jawaban di belakang'.tr, source.text, 2000)],
      action: 'Buat flashcard'.tr,
      onSubmit: (values) => controller.addFlashcard(
        front: values.first,
        back: values.last,
        highlightId: source.isNote ? null : source.id,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final chapter = item.chapterPosition;
    final place = [
      item.book.title,
      if (chapter != null) 'Bab @number'.trParams({'number': '$chapter'}).toLowerCase(),
    ].join(', ');

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: _color,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openMenu,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.isFromLibbi ? '${'Dari Libbi'.tr}: ${item.text}' : item.text,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 14, height: 1.55, color: AppColors.foreground),
                  ),
                  if (item.note case final note?) ...[
                    const SizedBox(height: 6),
                    Text(note, style: GoogleFonts.poppins(fontSize: 13, height: 1.5, color: AppColors.mutedForeground)),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF57534E)),
                        ),
                      ),
                      Icon(
                        item.isFromLibbi
                            ? Iconsax.magic_star
                            : item.isNote
                            ? Iconsax.note_1
                            : Iconsax.edit,
                        size: 17,
                        color: const Color(0xFF57534E),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
