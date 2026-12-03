import 'package:get/get.dart' show Get, GetNavigation, Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/highlight.dart';
import '../../../../data/models/readable_summary.dart';
import '../../../../routes/app_links.dart';
import '../../controllers/reader_controller.dart';

/// Every marked passage of the book. A tap opens its chapter.
abstract final class ReaderHighlightsSheet {
  static Future<void> show(ReaderController controller) async {
    final highlight = await AppSheet.showTall<Highlight>(
      title: 'Sorotanku'.tr,
      builder: (_) => _List(controller: controller),
    );

    if (highlight == null) {
      return;
    }

    final index = _indexOf(controller, highlight);

    if (index >= 0) {
      controller
        ..showChapter(index)
        ..highlights.select(highlight);
    } else if (highlight.summaryId case final summaryId? when summaryId != controller.summaryId) {
      // Marked in another length of the same book.
      await Get.toNamed<void>(
        AppLinks.reader(slug: controller.slug, summaryId: summaryId),
        arguments: ReaderOpening(chapterId: highlight.chapterId),
      );
    }
  }

  static int _indexOf(ReaderController controller, Highlight highlight) =>
      controller.summary.value?.chapters.indexWhere((chapter) => chapter.id == highlight.chapterId) ?? -1;
}

class _List extends StatefulWidget {
  const _List({required this.controller});

  final ReaderController controller;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  /// Null for every color.
  HighlightColor? _color;

  SummaryChapter? _chapterOf(Highlight highlight) =>
      widget.controller.summary.value?.chapters.where((chapter) => chapter.id == highlight.chapterId).firstOrNull;

  String _headingOf(Highlight highlight) {
    final chapter = _chapterOf(highlight);
    final position = chapter?.position ?? highlight.chapterPosition;
    final title = chapter?.title ?? highlight.chapterTitle;

    return [
      if (position != null) 'Bab @number'.trParams({'number': '$position'}),
      ?title,
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final all = [...widget.controller.highlights.all]
        ..sort((a, b) {
          final first = _chapterOf(a)?.position ?? a.chapterPosition ?? 0;
          final second = _chapterOf(b)?.position ?? b.chapterPosition ?? 0;

          return first != second ? first.compareTo(second) : a.start.compareTo(b.start);
        });

      if (all.isEmpty) {
        return SingleChildScrollView(
          child: AppEmptyState(
            icon: Iconsax.brush_1,
            title: 'Belum ada sorotan'.tr,
            description: 'Tahan teks, atau nyalakan stabilo lalu ketuk kalimat.'.tr,
          ),
        );
      }

      final shown = [...all.where((highlight) => _color == null || highlight.color == _color)];
      final children = <Widget>[];
      String? heading;

      for (final highlight in shown) {
        final current = _headingOf(highlight);

        if (current != heading) {
          heading = current;
          children.add(
            Padding(
              padding: EdgeInsets.fromLTRB(16, children.isEmpty ? 8 : 20, 16, 4),
              child: Text(
                current,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.mutedForeground),
              ),
            ),
          );
        }

        children.add(_Tile(highlight: highlight, isGone: _isGone(highlight)));
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              spacing: 8,
              children: [
                AppChip(
                  label: '${'Semua'.tr} ${all.length}',
                  isSelected: _color == null,
                  onTap: () => setState(() => _color = null),
                ),
                for (final color in HighlightColor.values)
                  if (all.any((highlight) => highlight.color == color))
                    AppChip(
                      label: '${color.label.tr} ${all.where((highlight) => highlight.color == color).length}',
                      isSelected: _color == color,
                      onTap: () => setState(() => _color = color),
                    ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
              children: children,
            ),
          ),
        ],
      );
    });
  }

  /// Only chapters that are loaded can be checked.
  bool _isGone(Highlight highlight) {
    final chapter = _chapterOf(highlight);

    return chapter != null && widget.controller.highlights.place(chapter, highlight) == null;
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.highlight, required this.isGone});

  final Highlight highlight;
  final bool isGone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return Semantics(
      button: true,
      label: highlight.color.label.tr,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(highlight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 2, 0, 2),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: highlight.color.ink, width: 4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                Text(highlight.quote, style: text.bodyMedium?.copyWith(height: 1.55)),
                if (highlight.note case final note?)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(Iconsax.note_1, size: 15, color: AppColors.mutedForeground),
                      ),
                      Expanded(child: Text(note, style: muted)),
                    ],
                  ),
                if (isGone) Text('Kalimat ini sudah berubah di ringkasan.'.tr, style: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
