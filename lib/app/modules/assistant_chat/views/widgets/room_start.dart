import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/libbi.dart';
import '../../controllers/assistant_chat_controller.dart';
import 'room_message.dart';

/// An empty room: how to talk, and what could be asked first.
class RoomStart extends StatelessWidget {
  const RoomStart({super.key, required this.controller, required this.room});

  final AssistantChatController controller;
  final LibbiRoom room;

  static const _modes = [
    (
      LibbiMode.ask,
      Iconsax.message_question,
      AppColors.primary,
      'Tanya isi buku',
      'Minta penjelasan bagian yang belum jelas',
    ),
    (
      LibbiMode.apply,
      Iconsax.lamp_charge,
      Color(0xFFB45309),
      'Terapkan ke hidupku',
      'Ceritakan keadaanmu, susun langkahnya',
    ),
    (LibbiMode.quiz, Iconsax.task_square, Color(0xFF1D4ED8), 'Uji pemahamanku', 'Libbi bertanya, kamu menjawab'),
    (LibbiMode.debate, Iconsax.judge, Color(0xFF6D28D9), 'Adu pendapat', 'Libbi mengajukan sudut pandang lain'),
  ];

  List<String> get _questions {
    if (controller.book == null) {
      return [
        'Buku apa yang cocok untukku?'.tr,
        'Rekomendasikan buku tentang kebiasaan.'.tr,
        'Aku ingin belajar mengatur uang.'.tr,
      ];
    }

    final chapter = controller.chapter;

    return [
      if (chapter != null) 'Apa inti bab ini?'.tr else 'Apa inti buku ini?'.tr,
      for (final other in room.chapters.where((other) => other.id != chapter?.id).skip(chapter == null ? 1 : 0).take(1))
        'Jelaskan “@title”.'.trParams({'title': other.title}),
      'Apa langkah pertama yang bisa kucoba?'.tr,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasBook = controller.book != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AppLibbi(size: 64)),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              hasBook ? 'Mau mulai dari mana?'.tr : 'Mau baca apa berikutnya?'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 21,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasBook
                ? 'Pilih cara berdiskusi, atau langsung tulis pertanyaanmu.'.tr
                : 'Ceritakan apa yang kamu cari, Libbi membantu memilih bukunya.'.tr,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 18),
          if (hasBook && controller.isMember && room.chapters.isNotEmpty)
            for (final (mode, icon, color, title, description) in _modes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Obx(
                  () => _Mode(
                    icon: icon,
                    color: color,
                    title: title.tr,
                    description: description.tr,
                    isSelected: controller.mode.value == mode,
                    onTap: () => controller.start(mode),
                  ),
                ),
              ),
          if (hasBook && room.chapters.isEmpty)
            AppAlert(
              title: 'Ringkasan bahasa ini belum ada'.tr,
              description: 'Libbi baru tahu gambaran umum buku ini.'.tr,
            ),
          if (controller.isMember) ...[
            const SizedBox(height: 10),
            Text('Coba tanyakan'.tr, style: text.titleSmall),
            const SizedBox(height: 10),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final question in _questions)
                    SuggestionChip(label: question, onTap: () => controller.ask(question)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Mode extends StatelessWidget {
  const _Mode({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: isSelected ? BorderSide(color: color, width: 1.5) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, size: 21, color: color),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        Text(description, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected ? Iconsax.tick_circle : Iconsax.arrow_right_3,
                    size: isSelected ? 20 : 16,
                    color: isSelected ? color : AppColors.mutedForeground,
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
