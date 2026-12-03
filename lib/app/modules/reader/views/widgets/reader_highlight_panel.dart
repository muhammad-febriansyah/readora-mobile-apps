import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/highlight.dart';
import '../../../../data/models/readable_summary.dart';
import '../../controllers/reader_controller.dart';
import '../../controllers/reader_highlights.dart';
import 'highlight_share.dart';
import 'reader_highlights_sheet.dart';

/// Over the buttons of the reader: what can be done with the selected or marked
/// text, or the colors of the marker tool.
class ReaderHighlightPanel extends StatelessWidget {
  const ReaderHighlightPanel({super.key, required this.controller, required this.summary});

  final ReaderController controller;
  final ReadableSummary summary;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final highlights = controller.highlights;
      final selected = highlights.selected;
      final pick = highlights.pick.value;

      final child = selected != null || pick != null
          ? _Passage(controller: controller, summary: summary, highlight: selected, pick: pick)
          : highlights.isMarking.value
          ? _Marker(controller: controller)
          : null;

      return AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutCubic,
        layoutBuilder: (current, previous) =>
            Stack(alignment: Alignment.bottomCenter, children: [...previous, ?current]),
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(animation),
          child: child,
        ),
        child: child == null
            ? const SizedBox(width: double.infinity)
            : _Surface(key: ValueKey(selected != null || pick != null), child: child),
      );
    });
  }
}

class _Surface extends StatelessWidget {
  const _Surface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      elevation: 24,
      shadowColor: const Color(0x66000000),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 0), child: child),
      ),
    );
  }
}

class _Passage extends StatelessWidget {
  const _Passage({required this.controller, required this.summary, required this.highlight, required this.pick});

  final ReaderController controller;
  final ReadableSummary summary;

  /// Null for text that is not marked yet.
  final Highlight? highlight;
  final TextPick? pick;

  ReaderHighlights get _highlights => controller.highlights;

  String get _quote => highlight?.quote ?? pick!.quote;

  int get _chapterId => highlight?.chapterId ?? pick!.chapterId;

  void _choose(HighlightColor color) {
    if (highlight case final highlight?) {
      _highlights.setColor(highlight, color);
    } else {
      _highlights.add(pick!, color);
    }
  }

  /// A note belongs to a marked passage, so new text is marked first.
  Future<void> _note() async {
    final existing = highlight;
    final chosen = pick;

    await AppSheet.show<void>(
      title: 'Catatan'.tr,
      builder: (_) => AppTextForm(
        fields: [('Apa yang ingin kamu ingat?'.tr, existing?.note ?? '', 1000)],
        action: 'Simpan catatan'.tr,
        // An empty note removes it, but new text is not marked for nothing.
        allowsEmpty: existing?.note != null,
        onSubmit: (values) async => existing != null
            ? _highlights.setNote(existing, values.single)
            : await _highlights.add(chosen!, _highlights.color.value, note: values.single) != null,
      ),
    );
  }

  Future<void> _flashcard() {
    final quote = _quote;
    final existing = highlight;

    return AppSheet.show<void>(
      title: 'Jadikan flashcard'.tr,
      builder: (_) => AppTextForm(
        fields: [('Pertanyaan di depan'.tr, '', 1000), ('Jawaban di belakang'.tr, quote, 2000)],
        action: 'Buat flashcard'.tr,
        onSubmit: (values) => _highlights.addFlashcard(front: values.first, back: values.last, highlight: existing),
      ),
    );
  }

  Future<void> _share() {
    final chapter = summary.chapters.where((chapter) => chapter.id == _chapterId).firstOrNull;

    return HighlightShare.open(
      quote: _quote,
      bookTitle: summary.book.title,
      chapterTitle: chapter == null
          ? null
          : '${'Bab @number'.trParams({'number': '${chapter.position}'})}, ${chapter.title}',
      color: highlight?.color ?? _highlights.color.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final highlight = this.highlight;
    final note = highlight?.note;
    final text = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: (highlight?.color ?? HighlightColor.green).ink, width: 3)),
                ),
                child: Text(
                  _quote.replaceAll('\n', ' '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(height: 1.5),
                ),
              ),
            ),
            IconButton(
              onPressed: _highlights.close,
              tooltip: 'Tutup'.tr,
              icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.mutedForeground),
            ),
          ],
        ),
        if (note != null) ...[
          const SizedBox(height: 6),
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
        const SizedBox(height: 12),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(
            spacing: 8,
            children: [
              for (final color in HighlightColor.values)
                Expanded(
                  child: _ColorChoice(color: color, isSelected: highlight?.color == color, onTap: () => _choose(color)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Action(icon: Iconsax.export_1, label: 'Bagikan'.tr, onTap: _share),
              _Action(icon: Iconsax.note_1, label: 'Catatan'.tr, onTap: _note),
              _Action(
                icon: Iconsax.magic_star,
                label: 'Bahas'.tr,
                color: AppColors.primary,
                onTap: () => controller.discuss(_quote, chapterId: _chapterId),
              ),
              _Action(icon: Iconsax.card, label: 'Flashcard'.tr, onTap: _flashcard),
              _Action(icon: Iconsax.copy, label: 'Salin'.tr, onTap: () => _highlights.copy(_quote)),
              if (highlight != null)
                _Action(
                  icon: Iconsax.trash,
                  label: 'Hapus'.tr,
                  color: AppColors.destructive,
                  onTap: () => _highlights.delete(highlight),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({required this.color, required this.isSelected, required this.onTap});

  final HighlightColor color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: color.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isSelected ? BorderSide(color: color.ink, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                color.label.tr,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: const Color(0xFF27272A),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap, this.color = AppColors.foreground});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              spacing: 6,
              children: [
                Container(
                  height: 46,
                  constraints: const BoxConstraints(maxWidth: 50),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color == AppColors.primary ? AppColors.accent : AppColors.heat.first,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 21, color: color),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.foreground)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The colors of the marker tool and how much is marked here.
class _Marker extends StatelessWidget {
  const _Marker({required this.controller});

  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Obx(() {
      final highlights = controller.highlights;
      final chapter = controller.chapter;
      final count = chapter == null ? 0 : highlights.of(chapter.id).length;
      // Read here: the layout builder below runs outside this Obx.
      final selectedColor = highlights.color.value;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ketuk kalimat untuk menyorot'.tr, style: text.titleSmall),
                    Text(
                      '@count disorot di bab ini'.trParams({'count': '$count'}),
                      style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: () => ReaderHighlightsSheet.show(controller), child: Text('Sorotanku'.tr)),
            ],
          ),
          const SizedBox(height: 8),
          // The button moves under the colors when they leave it too little room.
          LayoutBuilder(
            builder: (context, constraints) {
              final colors = <Widget>[
                for (final color in HighlightColor.values)
                  Semantics(
                    button: true,
                    selected: selectedColor == color,
                    label: color.label.tr,
                    child: Tooltip(
                      message: color.label.tr,
                      excludeFromSemantics: true,
                      child: GestureDetector(
                        onTap: () => highlights.color.value = color,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color.fill,
                            shape: BoxShape.circle,
                            border: Border.all(color: color.ink, width: selectedColor == color ? 2.5 : 1),
                          ),
                          child: selectedColor == color ? Icon(Icons.check_rounded, size: 20, color: color.ink) : null,
                        ),
                      ),
                    ),
                  ),
              ];
              final done = AppButton(label: 'Selesai'.tr, isExpanded: true, onPressed: highlights.reset);
              final isTight = constraints.maxWidth - 216 < 90 * MediaQuery.textScalerOf(context).scale(1);

              return isTight
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: colors),
                        done,
                      ],
                    )
                  : Row(
                      spacing: 10,
                      children: [
                        ...colors,
                        Expanded(child: done),
                      ],
                    );
            },
          ),
        ],
      );
    });
  }
}
