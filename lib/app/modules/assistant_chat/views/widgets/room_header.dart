import 'package:get/get.dart' show Get, GetNavigation, Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/libbi.dart';
import '../../controllers/assistant_chat_controller.dart';

/// The book, and which chapter the talk is about or how far the quiz is.
class RoomHeader extends StatelessWidget {
  const RoomHeader({super.key, required this.controller, this.isTyping = false});

  final AssistantChatController controller;

  /// The keyboard is open, so the chapter strip makes room for the message.
  final bool isTyping;

  Future<void> _openMenu() async {
    final action = await AppSheet.show<VoidCallback>(
      title: controller.book?.title ?? 'Obrolan bebas'.tr,
      builder: (context) {
        AppMenuTile tile(IconData icon, String label, VoidCallback action, {bool isDestructive = false}) => AppMenuTile(
          icon: icon,
          label: label,
          isDestructive: isDestructive,
          onTap: () => Navigator.of(context).pop(action),
        );

        return Column(
          children: [
            if (controller.book case final book?) tile(Iconsax.book_1, 'Buka buku'.tr, () => controller.openBook(book)),
            if (controller.mode.value == LibbiMode.quiz)
              tile(Iconsax.close_circle, 'Hentikan uji pemahaman'.tr, controller.stopQuiz),
            if (controller.canDelete) tile(Iconsax.trash, 'Hapus ruang'.tr, controller.delete, isDestructive: true),
          ],
        );
      },
    );

    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final book = controller.book;
      final chapters = controller.room.value?.chapters ?? const <LibbiChapter>[];
      final quiz = controller.mode.value == LibbiMode.quiz ? controller.openQuiz : null;
      final chapter = controller.chapter;
      final hasMenu = book != null || controller.messages.isNotEmpty;

      final subtitle = switch ((quiz, chapter)) {
        (final quiz?, _) => 'Uji pemahaman, @number dari @total'.trParams({
          'number': '${quiz.number}',
          'total': '${quiz.total}',
        }),
        (_, final chapter?) => '${'Bab @number'.trParams({'number': '${chapter.position}'})}, ${chapter.title}',
        _ when book == null => 'Cari ide bacaan berikutnya'.tr,
        _ => 'Ruang diskusi dengan Libbi'.tr,
      };

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top + 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 10,
              children: [
                AppRoundButton(
                  tooltip: 'Kembali'.tr,
                  onTap: Get.back<void>,
                  child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.onPrimary),
                ),
                if (book != null)
                  AppCover(title: book.title, url: book.coverUrl, width: 36, radius: 6)
                else
                  const AppLibbi(size: 40, background: AppColors.card, color: AppColors.primary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          book?.title ?? 'Obrolan bebas'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          height: 1.4,
                          color: AppColors.onPrimary.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasMenu)
                  AppRoundButton(
                    tooltip: 'Pilihan lain'.tr,
                    onTap: _openMenu,
                    child: const Icon(Iconsax.more, size: 20, color: AppColors.onPrimary),
                  ),
              ],
            ),
          ),
          if (quiz != null)
            _QuizProgress(quiz: quiz)
          // Hidden while typing, so a long message keeps room above the keyboard.
          else if (chapters.isNotEmpty && !isTyping)
            _Chapters(controller: controller, chapters: chapters)
          else
            const SizedBox(height: 16),
        ],
      );
    });
  }
}

class _QuizProgress extends StatelessWidget {
  const _QuizProgress({required this.quiz});

  final LibbiQuiz quiz;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: AppRadius.fullAll,
          child: TweenAnimationBuilder(
            tween: Tween<double>(end: quiz.number / quiz.total),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              color: AppColors.onPrimary,
              backgroundColor: AppColors.onPrimary.withValues(alpha: 0.2),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chapters extends StatelessWidget {
  const _Chapters({required this.controller, required this.chapters});

  final AssistantChatController controller;
  final List<LibbiChapter> chapters;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox(
        height: 70,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            for (final (id, label) in [
              (null, 'Seluruh isi'.tr),
              for (final chapter in chapters) (chapter.id, 'Bab @number'.trParams({'number': '${chapter.position}'})),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: AppHeaderPill(
                  label: label,
                  isSelected: controller.chapterId.value == id,
                  onTap: () => controller.showChapter(id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
