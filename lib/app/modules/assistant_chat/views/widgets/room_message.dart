import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../../../data/models/libbi.dart';
import '../../controllers/assistant_chat_controller.dart';
import 'room_report_sheet.dart';

/// What the reader said.
class ReaderBubble extends StatelessWidget {
  const ReaderBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, left: 56),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(text, style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: AppColors.onPrimary)),
        ),
      ),
    );
  }
}

/// The face of Libbi with something next to it.
class _Beside extends StatelessWidget {
  const _Beside({required this.child, this.color = AppColors.card});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        const AppLibbi(size: 30),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(6),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), offset: Offset(0, 8), blurRadius: 20, spreadRadius: -12),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// A bubble of Libbi outside a room, for the example readers without a
/// membership see.
class LibbiBubble extends StatelessWidget {
  const LibbiBubble({super.key, required this.text, this.color = AppColors.card});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => _Beside(
    color: color,
    child: BoldText(text: text),
  );
}

class LibbiTyping extends StatelessWidget {
  const LibbiTyping({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Semantics(
        liveRegion: true,
        label: 'Libbi sedang menulis'.tr,
        child: const _Beside(child: _Dots()),
      ),
    );
  }
}

class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 0.5;
    } else {
      _animation.repeat();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 20,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var dot = 0; dot < 3; dot++)
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: _opacity(dot)),
                ),
                child: const SizedBox.square(dimension: 8),
              ),
          ],
        ),
      ),
    );
  }

  /// One dot after the other gets strong and fades again.
  double _opacity(int dot) {
    final phase = (_animation.value - dot * 0.18) % 1;

    return phase < 0.5 ? 0.25 + 1.5 * (0.5 - (phase - 0.25).abs() - 0.25).clamp(0, 0.5) : 0.25;
  }
}

/// An answer with its sources, or the next question of a quiz.
class LibbiAnswer extends StatelessWidget {
  const LibbiAnswer({
    super.key,
    required this.controller,
    required this.message,
    required this.isLast,
    this.answer,
    this.isAnswerCorrect,
  });

  final AssistantChatController controller;
  final LibbiMessage message;

  /// Only the last answer offers what to say next.
  final bool isLast;

  /// What the reader answered to the question in this message.
  final String? answer;
  final bool? isAnswerCorrect;

  @override
  Widget build(BuildContext context) {
    final quiz = message.quiz;
    final question = quiz?.question;
    final verdict = switch (quiz?.isCorrect) {
      true => ('Tepat.'.tr, AppColors.primary),
      false => ('Belum tepat.'.tr, AppColors.onWarning),
      null => null,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          _Beside(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoldText(text: message.content, lead: verdict),
                if (message.sources.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final source in message.sources)
                        _Source(source: source, onTap: () => controller.openSource(source)),
                    ],
                  ),
                ],
                for (final book in message.books) ...[
                  const SizedBox(height: 10),
                  _Book(book: book, onTap: () => controller.openBook(book)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 38),
            child: _Actions(controller: controller, message: message),
          ),
          if (question != null)
            _Beside(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BoldText(text: question),
                  for (final choice in quiz!.choices)
                    _Choice(
                      label: choice,
                      isChosen: answer == choice,
                      isCorrect: isAnswerCorrect,
                      onTap: isLast ? () => controller.ask(choice) : null,
                    ),
                ],
              ),
            ),
          if (isLast) ..._next(quiz),
        ],
      ),
    );
  }

  List<Widget> _next(LibbiQuiz? quiz) {
    final suggestions = quiz?.question != null ? ['Beri petunjuk'.tr, 'Lewati'.tr] : message.suggestions;

    return [
      if (suggestions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(left: 38, top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final suggestion in suggestions)
                SuggestionChip(label: suggestion, onTap: () => controller.ask(suggestion)),
            ],
          ),
        ),
    ];
  }
}

class _Source extends StatelessWidget {
  const _Source({required this.source, required this.onTap});

  final LibbiSource source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = 'Bab @number'.trParams({'number': '${source.position}'});

    return Semantics(
      button: true,
      label: 'Buka @chapter, @title'.trParams({'chapter': label, 'title': source.title}),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.accent,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                const Icon(Iconsax.book_1, size: 15, color: AppColors.onAccent),
                Text(
                  label,
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.onAccent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Book extends StatelessWidget {
  const _Book({required this.book, required this.onTap});

  final BookItem book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Material(
      color: AppColors.background,
      borderRadius: AppRadius.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            spacing: 12,
            children: [
              AppCover(title: book.title, url: book.coverUrl, width: 38, radius: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                    Text(
                      book.authorLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
              const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.isChosen, required this.isCorrect, required this.onTap});

  final String label;
  final bool isChosen;

  /// Null until Libbi has judged the answer.
  final bool? isCorrect;

  /// Null once the question was answered.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isWrong = isChosen && isCorrect == false;
    final color = isWrong ? AppColors.onWarning : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        button: onTap != null,
        selected: isChosen,
        child: Material(
          color: !isChosen
              ? AppColors.card
              : isWrong
              ? AppColors.warning
              : AppColors.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: isChosen ? color : AppColors.border, width: isChosen ? 1.5 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        height: 1.4,
                        color: isChosen ? color : AppColors.foreground,
                      ),
                    ),
                  ),
                  if (isChosen && isCorrect != null)
                    Icon(isWrong ? Iconsax.close_circle : Iconsax.tick_circle, size: 20, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.controller, required this.message});

  final AssistantChatController controller;
  final LibbiMessage message;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSaved = controller.savedNotes.contains(message.id);

      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _action(Iconsax.copy, 'Salin'.tr, () => controller.copy(message)),
          if (controller.book?.id != null)
            _action(
              isSaved ? Iconsax.tick_circle : Iconsax.note_1,
              isSaved ? 'Tercatat'.tr : 'Jadikan catatan'.tr,
              isSaved ? null : () => controller.saveNote(message),
            ),
          _action(
            Iconsax.flag,
            message.isReported ? 'Dilaporkan'.tr : 'Laporkan'.tr,
            message.isReported ? null : () => RoomReportSheet.show(controller, message),
          ),
        ],
      );
    });
  }

  /// An outlined pill under the answer.
  Widget _action(IconData icon, String label, VoidCallback? onTap) => Semantics(
    button: true,
    enabled: onTap != null,
    child: Material(
      color: AppColors.card,
      shape: const StadiumBorder(side: BorderSide(color: Color(0xFFE5E6EA))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 34),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Icon(icon, size: 15, color: const Color(0xFF444444)),
                Text(
                  label,
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF444444)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Something the reader could say next.
class SuggestionChip extends StatelessWidget {
  const SuggestionChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: AppColors.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text in which `**stars**` mean bold.
class BoldText extends StatelessWidget {
  const BoldText({super.key, required this.text, this.lead});

  final String text;

  /// A bold word in its own color before the text.
  final (String, Color)? lead;

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.poppins(fontSize: 14, height: 1.6, color: AppColors.foreground);
    final bold = GoogleFonts.poppins(textStyle: style, fontWeight: FontWeight.w600);

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          if (lead case (final word, final color))
            TextSpan(
              text: '$word ',
              style: bold.copyWith(color: color),
            ),
          for (final (index, part) in text.split('**').indexed) TextSpan(text: part, style: index.isOdd ? bold : null),
        ],
      ),
    );
  }
}
