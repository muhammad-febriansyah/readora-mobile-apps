import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/reading_list.dart';
import '../../../routes/app_links.dart';
import '../../library/controllers/reading_lists_controller.dart';
import '../../library/views/widgets/library_lists.dart';
import '../../library/views/widgets/list_forms.dart';

/// The books of a reading plan, which the reader ticks off.
class ReadingPlanDetailView extends StatefulWidget {
  const ReadingPlanDetailView({super.key});

  @override
  State<ReadingPlanDetailView> createState() => _ReadingPlanDetailViewState();
}

class _ReadingPlanDetailViewState extends State<ReadingPlanDetailView> {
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
        greenHeight: 150,
        onRefresh: _lists.reload,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: AppPageBar(
            title: 'Rencana baca'.tr,
            action: plan == null
                ? null
                : AppRoundButton(
                    tooltip: 'Pilihan lain'.tr,
                    onTap: () => _openMenu(plan),
                    child: const Icon(Iconsax.more, size: 20, color: AppColors.onPrimary),
                  ),
          ),
        ),
        children: [
          if (plan != null) ...[
            AppPageCard(child: _Summary(plan: plan)),
            AppPageCard(
              top: 12,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final (index, item) in plan.books.indexed)
                    AppBookTile(
                      key: ValueKey(item.book.slug),
                      book: item.book,
                      showsRating: false,
                      subtitle: item.isCompleted ? 'Selesai'.tr : 'Belum selesai'.tr,
                      isLast: index == plan.books.length - 1,
                      onTap: () => Get.toNamed<void>(
                        AppLinks.bookDetail(item.book.slug),
                        arguments: BookOpening(book: item.book),
                      ),
                      trailing: IconButton(
                        onPressed: () => _lists.setCompleted(plan, item.book, isCompleted: !item.isCompleted),
                        tooltip: item.isCompleted ? 'Tandai belum selesai'.tr : 'Tandai selesai'.tr,
                        icon: Icon(
                          item.isCompleted ? Iconsax.tick_circle : Iconsax.record,
                          size: 26,
                          color: item.isCompleted ? AppColors.primary : AppColors.mutedForeground,
                        ),
                      ),
                    ),
                ],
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

class _Summary extends StatelessWidget {
  const _Summary({required this.plan});

  final ReadingPlan plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final target = plan.targetDate;

    return Row(
      spacing: 16,
      children: [
        PlanRing(percent: plan.percent, size: 64),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plan.title, style: text.titleMedium),
              Text(
                [
                  '@count dari @total buku'.trParams({
                    'count': '${plan.completedCount}',
                    'total': '${plan.books.length}',
                  }),
                  if (target != null) 'target @date'.trParams({'date': DateText.dayMonthYear(target)}),
                ].join(', '),
                style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
              ),
              if (plan.goal case final goal?) ...[const SizedBox(height: 6), Text(goal, style: text.bodyMedium)],
            ],
          ),
        ),
      ],
    );
  }
}
