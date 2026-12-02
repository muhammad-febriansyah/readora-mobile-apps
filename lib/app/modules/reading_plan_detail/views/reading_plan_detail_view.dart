import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/reading_list.dart';
import '../../../routes/app_links.dart';
import '../../library/controllers/reading_lists_controller.dart';
import '../../library/views/widgets/list_forms.dart';
import 'widgets/plan_steps.dart';

/// The books of a reading plan, which the reader ticks off.
class ReadingPlanDetailView extends StatefulWidget {
  const ReadingPlanDetailView({super.key});

  @override
  State<ReadingPlanDetailView> createState() => _ReadingPlanDetailViewState();
}

class _ReadingPlanDetailViewState extends State<ReadingPlanDetailView> {
  /// How far the green runs under the card.
  static const _cardOverlap = 24.0;

  final _lists = Get.find<ReadingListsController>();
  late final int _id;

  @override
  void initState() {
    super.initState();
    _id = int.tryParse(Get.parameters['id'] ?? '') ?? 0;

    if (_lists.plans.value == null) {
      _lists.load();
    }
  }

  Future<void> _openMenu(ReadingPlan plan) async {
    final action = await AppSheet.show<String>(
      title: plan.title,
      builder: (context) => Column(
        children: [
          AppMenuTile(
            icon: Iconsax.edit_2,
            label: 'Ubah rencana baca'.tr,
            onTap: () => Navigator.of(context).pop('edit'),
          ),
          AppMenuTile(
            icon: Iconsax.trash,
            label: 'Hapus rencana'.tr,
            isDestructive: true,
            onTap: () => Navigator.of(context).pop('delete'),
          ),
        ],
      ),
    );

    if (action == 'edit') {
      await PlanForm.show(_lists, plan: plan);
    } else if (action == 'delete' && await _lists.deletePlan(plan) && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plan = _lists.plan(_id);
      final error = _lists.error.value;

      return AppGreenPage(
        greenHeight: 0,
        backdrop: const SizedBox.shrink(),
        onRefresh: _lists.reload,
        // The title can wrap, so the header paints the green to its own end.
        header: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -(MediaQuery.paddingOf(context).top + 400),
              left: 0,
              right: 0,
              bottom: -_cardOverlap,
              child: const AppGreenBackdrop(),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPageBar(
                  title: '',
                  action: plan == null
                      ? null
                      : AppRoundButton(
                          tooltip: 'Pilihan lain'.tr,
                          onTap: () => _openMenu(plan),
                          child: const Icon(Iconsax.more, size: 20, color: AppColors.onPrimary),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
                  child: _Heading(plan: plan),
                ),
              ],
            ),
          ],
        ),
        children: [
          if (plan != null) ...[
            if (plan.books.isNotEmpty)
              AppPageCard(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 4),
                child: PlanSteps(
                  plan: plan,
                  onOpen: (book) =>
                      Get.toNamed<void>(AppLinks.bookDetail(book.slug), arguments: BookOpening(book: book)),
                  onToggle: (book, {required isCompleted}) => _lists.setCompleted(plan, book, isCompleted: isCompleted),
                ),
              ),
          ] else
            AppPageCard(
              minHeight: 280,
              child: error != null
                  ? AppLoadError(message: error, onRetry: _lists.load)
                  : _lists.plans.value != null
                  ? AppEmptyState(icon: Iconsax.calendar_1, title: 'Rencana tidak ditemukan'.tr)
                  : const AppLoadingMore(),
            ),
        ],
      );
    });
  }
}

/// The title of the plan and how far the reader is, on the green.
class _Heading extends StatelessWidget {
  const _Heading({required this.plan});

  final ReadingPlan? plan;

  @override
  Widget build(BuildContext context) {
    final plan = this.plan;
    final target = plan?.targetDate;
    final soft = GoogleFonts.poppins(fontSize: 13, color: AppColors.onPrimary.withValues(alpha: 0.85));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            plan?.title ?? 'Rencana baca'.tr,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 22,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: AppColors.onPrimary,
            ),
          ),
        ),
        if (plan != null) ...[
          Text(
            [
              '@count dari @total buku'.trParams({'count': '${plan.completedCount}', 'total': '${plan.books.length}'}),
              if (target != null) 'target @date'.trParams({'date': DateText.dayMonthYear(target)}),
            ].join(', '),
            style: soft,
          ),
          if (plan.goal case final goal?) ...[
            const SizedBox(height: 6),
            Text(goal, maxLines: 3, overflow: TextOverflow.ellipsis, style: soft),
          ],
        ],
      ],
    );
  }
}
