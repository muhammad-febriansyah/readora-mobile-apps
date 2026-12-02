import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_category.dart';
import '../controllers/interests_controller.dart';

/// Topics on green, and below them the books they would bring home.
class InterestsView extends GetView<InterestsController> {
  const InterestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final page = AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Topics(controller: controller),
              Transform.translate(
                offset: const Offset(0, -30),
                child: _Preview(controller: controller),
              ),
            ],
          ),
        ),
        bottomNavigationBar: AppBottomBar(
          child: Obx(() {
            final count = controller.selectedIds.length;

            return Semantics(
              liveRegion: true,
              child: AppButton(
                label: switch (count) {
                  0 when controller.isAfterRegister => 'Pilih minimal 1 topik'.tr,
                  0 => 'Simpan tanpa minat'.tr,
                  _ when controller.isAfterRegister => 'Lanjut dengan @count topik'.trParams({'count': '$count'}),
                  _ => 'Simpan @count topik'.trParams({'count': '$count'}),
                },
                icon: controller.isAfterRegister ? Iconsax.arrow_right_3 : Iconsax.tick_circle,
                size: AppButtonSize.lg,
                isExpanded: true,
                isLoading: controller.isSaving.value,
                onPressed: controller.canSave ? controller.save : null,
              ),
            );
          }),
        ),
      ),
    );

    if (controller.isAfterRegister) {
      return page;
    }

    return Obx(
      () => PopScope(
        canPop: !controller.hasChanges && !controller.isSaving.value,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            controller.leave();
          }
        },
        child: page,
      ),
    );
  }
}

class _Topics extends StatelessWidget {
  const _Topics({required this.controller});

  final InterestsController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final white = AppColors.onPrimary;

    return Stack(
      children: [
        const Positioned.fill(child: AppGreenBackdrop()),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      if (!controller.isAfterRegister)
                        AppRoundButton(
                          tooltip: 'Kembali'.tr,
                          onTap: controller.leave,
                          child: Icon(Iconsax.arrow_left_2, size: 20, color: white),
                        ),
                      const Spacer(),
                      if (controller.isAfterRegister)
                        TextButton(
                          onPressed: controller.skip,
                          style: TextButton.styleFrom(foregroundColor: white),
                          child: Text('Lewati'.tr),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Apa minat bacamu?'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 27,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: white,
                          ),
                        ),
                      ),
                      Text(
                        'Ketuk topik, lalu lihat contoh buku yang akan muncul.'.tr,
                        style: text.bodyMedium?.copyWith(color: white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Semantics(
                        label: 'Memuat topik'.tr,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 9,
                          children: [
                            for (final width in const <double>[150, 120, 96, 140, 110, 130, 90, 150])
                              Container(
                                width: width,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                          ],
                        ),
                      );
                    }

                    final error = controller.loadError.value;

                    if (error != null) {
                      return _Notice(
                        icon: Iconsax.danger,
                        message: error,
                        action: AppButton(
                          label: 'Coba lagi'.tr,
                          icon: Iconsax.refresh,
                          variant: AppButtonVariant.outline,
                          onPressed: controller.load,
                        ),
                      );
                    }

                    if (controller.categories.isEmpty) {
                      return _Notice(icon: Iconsax.book, message: 'Topik muncul setelah ada buku yang terbit.'.tr);
                    }

                    return Wrap(
                      spacing: 8,
                      runSpacing: 9,
                      children: [
                        for (final category in controller.categories)
                          _TopicChip(
                            key: ValueKey(category.id),
                            category: category,
                            isSelected: controller.selectedIds.contains(category.id),
                            onTap: () => controller.toggle(category.id),
                          ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({super.key, required this.category, required this.isSelected, required this.onTap});

  final BookCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.primary : AppColors.onPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.card : AppColors.onPrimary.withValues(alpha: 0.14),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.fromLTRB(12, 9, 15, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(isSelected ? Iconsax.tick_circle : Iconsax.add, size: 17, color: foreground),
                Flexible(
                  child: Text(
                    category.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 13.5, fontWeight: FontWeight.w500, color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White text on green, for when the topics cannot be shown.
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 10,
          children: [
            Icon(icon, size: 20, color: AppColors.onPrimary),
            Expanded(
              child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.onPrimary)),
            ),
          ],
        ),
        ?action,
      ],
    );
  }
}

/// Two rows of covers the chosen topics would bring.
class _Preview extends StatelessWidget {
  const _Preview({required this.controller});

  final InterestsController controller;

  static const _columns = 4;
  static const _spacing = 10.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return AppPageCard(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final count = controller.selectedIds.length;
        final books = controller.preview;
        final error = controller.previewError.value;
        final isLoading = controller.isPreviewLoading.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Contoh di Berandamu'.tr, style: text.titleMedium)),
                if (count > 0) Text('dari @count topik'.trParams({'count': '$count'}), style: muted),
              ],
            ),
            const SizedBox(height: 12),
            if (count == 0)
              _Hint(icon: Iconsax.book_1, message: 'Pilih topik untuk melihat contoh buku.'.tr)
            else if (error != null)
              _Hint(icon: Iconsax.danger, message: error)
            else if (!isLoading && books.isEmpty)
              _Hint(icon: Iconsax.book_1, message: 'Belum ada buku untuk topik ini.'.tr)
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - _spacing * (_columns - 1)) / _columns;

                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: isLoading ? 0.45 : 1,
                    child: Wrap(
                      spacing: _spacing,
                      runSpacing: _spacing,
                      children: [
                        if (books.isEmpty)
                          for (var cover = 0; cover < _columns * 2; cover++)
                            AppSkeleton(width: width, height: width * 1.5, radius: 8)
                        else
                          for (final book in books)
                            AppCover(title: book.title, url: book.coverUrl, width: width, radius: 8),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      }),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, size: 22, color: AppColors.mutedForeground),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
            ),
          ),
        ],
      ),
    );
  }
}
