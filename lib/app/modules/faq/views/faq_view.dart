import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/simple_html.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../controllers/faq_controller.dart';
import 'widgets/faq_contact.dart';

/// A white page: a search field over the questions, which open in place, and a
/// card at the bottom that leads to the contacts.
class FaqView extends GetView<FaqController> {
  const FaqView({super.key});

  @override
  Widget build(BuildContext context) {
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.card,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageBar(title: 'Bantuan'.tr, color: AppColors.foreground, buttonColor: AppColors.background),
              Expanded(
                child: AppRefresh(
                  onRefresh: controller.reload,
                  builder: (context, physics) => SingleChildScrollView(
                    physics: physics,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: controller.searchText,
                          hint: 'Cari pertanyaan'.tr,
                          prefixIcon: Iconsax.search_normal,
                          isFilled: true,
                          textInputAction: TextInputAction.search,
                          onChanged: controller.search,
                        ),
                        const SizedBox(height: 8),
                        _Questions(controller: controller),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isTyping) FaqContactCard(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}

class _Questions extends StatelessWidget {
  const _Questions({required this.controller});

  final FaqController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.list.value;
      final error = controller.error.value;

      if (list == null) {
        return error == null
            ? Semantics(
                label: 'Memuat'.tr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var row = 0; row < 5; row++)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          spacing: 16,
                          children: [
                            Expanded(child: AppSkeleton(height: 14)),
                            AppSkeleton(width: 18, height: 14),
                          ],
                        ),
                      ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(top: 24),
                child: AppLoadError(message: error, onRetry: controller.load),
              );
      }

      if (list.items.isEmpty) {
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: AppEmptyState(
            icon: Iconsax.message_question,
            title: 'Belum ada pertanyaan umum'.tr,
            description: 'Hubungi kami lewat kontak di bawah.'.tr,
          ),
        );
      }

      final items = controller.matching(list.items);
      final categories = <String>{for (final item in list.items) ?item.category}.toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Chips only help when there is more than one category to choose from.
          if (categories.length > 1)
            _Categories(categories: categories, chosen: controller.category.value, onChoose: controller.choose),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: AppEmptyState(
                icon: Iconsax.search_normal,
                title: 'Tidak ada pertanyaan yang cocok'.tr,
                description: 'Coba kata lain, atau hubungi kami.'.tr,
              ),
            )
          else
            for (final (index, item) in items.indexed)
              _Question(controller: controller, item: item, isFirst: index == 0),
        ],
      );
    });
  }
}

/// One question that opens to its answer.
class _Question extends StatelessWidget {
  const _Question({required this.controller, required this.item, required this.isFirst});

  final FaqController controller;
  final FaqItem item;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: isFirst ? null : const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Obx(() {
        final isOpen = controller.openId.value == item.id;

        return Semantics(
          button: true,
          expanded: isOpen,
          child: InkWell(
            onTap: () => controller.toggle(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: AnimatedSize(
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                curve: Curves.easeOutCubic,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Text(
                            item.question,
                            style: text.titleSmall?.copyWith(fontWeight: isOpen ? FontWeight.w600 : FontWeight.w500),
                          ),
                        ),
                        Icon(
                          isOpen ? Iconsax.arrow_up_2 : Iconsax.arrow_down_1,
                          size: 18,
                          color: AppColors.mutedForeground,
                        ),
                      ],
                    ),
                    if (isOpen)
                      Text(
                        SimpleHtml.toText(item.answer),
                        style: text.bodyMedium?.copyWith(height: 1.6, color: AppColors.mutedForeground),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// "Semua" and one chip per category, in the order the admin set them.
class _Categories extends StatelessWidget {
  const _Categories({required this.categories, required this.chosen, required this.onChoose});

  final List<String> categories;
  final String? chosen;
  final ValueChanged<String?> onChoose;

  static String _label(String category) => switch (category) {
    'general' => 'Umum'.tr,
    'membership' => 'Membership'.tr,
    _ => category,
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Row(
        spacing: 8,
        children: [
          AppChip(label: 'Semua'.tr, isSelected: chosen == null, onTap: () => onChoose(null)),
          for (final category in categories)
            AppChip(label: _label(category), isSelected: chosen == category, onTap: () => onChoose(category)),
        ],
      ),
    );
  }
}
