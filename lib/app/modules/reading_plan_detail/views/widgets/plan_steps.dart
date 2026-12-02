import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../../../data/models/reading_list.dart';

typedef PlanToggle = void Function(BookItem book, {required bool isCompleted});

/// The books of a plan as steps on a line. The first unfinished one stands out.
class PlanSteps extends StatelessWidget {
  const PlanSteps({super.key, required this.plan, required this.onOpen, required this.onToggle});

  static const _dotArea = 44.0;
  static const _line = Color(0xFFE3E5E9);

  final ReadingPlan plan;
  final ValueChanged<BookItem> onOpen;
  final PlanToggle onToggle;

  @override
  Widget build(BuildContext context) {
    final next = plan.books.indexWhere((item) => !item.isCompleted);

    final last = plan.books.length - 1;

    return Column(
      children: [
        for (final (index, item) in plan.books.indexed)
          IntrinsicHeight(
            child: Row(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The line runs from dot to dot through the gap between steps.
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 0,
                      bottom: 0,
                      width: 2,
                      child: Column(
                        children: [
                          Expanded(child: ColoredBox(color: index == 0 ? Colors.transparent : _line)),
                          Expanded(child: ColoredBox(color: index == last ? Colors.transparent : _line)),
                        ],
                      ),
                    ),
                    _Dot(
                      isCompleted: item.isCompleted,
                      isNext: index == next,
                      onTap: () => onToggle(item.book, isCompleted: !item.isCompleted),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 5, bottom: index == last ? 0 : 5),
                    child: _Step(
                      book: item.book,
                      isCompleted: item.isCompleted,
                      isNext: index == next,
                      onOpen: () => onOpen(item.book),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Ticks a book off, or back on.
class _Dot extends StatelessWidget {
  const _Dot({required this.isCompleted, required this.isNext, required this.onTap});

  static const _gold = Color(0xFFF2C14E);

  final bool isCompleted;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = isCompleted ? AppColors.primary : (isNext ? _gold : AppColors.card);
    final edge = isCompleted ? AppColors.primary : (isNext ? _gold : const Color(0xFFC9CCD2));
    final label = isCompleted ? 'Tandai belum selesai'.tr : 'Tandai selesai'.tr;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        checked: isCompleted,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: SizedBox.square(
            dimension: PlanSteps._dotArea,
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: edge, width: 2),
                ),
                child: isCompleted ? const Icon(Icons.check_rounded, size: 15, color: AppColors.onPrimary) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.book, required this.isCompleted, required this.isNext, required this.onOpen});

  final BookItem book;
  final bool isCompleted;
  final bool isNext;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const faded = Color(0xFF9A9DA3);
    final status = isNext ? 'Berikutnya'.tr : (isCompleted ? 'Selesai'.tr : 'Belum dibaca'.tr);

    final content = Row(
      spacing: 10,
      children: [
        Opacity(
          opacity: isCompleted ? 0.6 : 1,
          child: AppCover(title: book.title, url: book.coverUrl, width: isNext ? 44 : 34, radius: 5),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(color: isCompleted ? faded : null),
              ),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  color: isNext ? const Color(0xFFB45309) : faded,
                  fontWeight: isNext ? FontWeight.w500 : null,
                ),
              ),
            ],
          ),
        ),
        if (isNext)
          ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.fullAll),
              child: Text(
                'Baca'.tr,
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
              ),
            ),
          ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        boxShadow: isNext
            ? const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 12), blurRadius: 24, spreadRadius: -16)]
            : null,
      ),
      child: Material(
        color: isNext ? AppColors.card : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: isNext ? const BorderSide(color: AppColors.mutedSurface) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isNext ? 10 : 4, vertical: isNext ? 10 : 4),
            child: content,
          ),
        ),
      ),
    );
  }
}
