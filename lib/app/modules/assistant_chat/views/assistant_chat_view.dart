import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/cover_tint.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/libbi.dart';
import '../../../data/repositories/annotation_repository.dart';
import '../../../data/repositories/assistant_repository.dart';
import '../controllers/assistant_chat_controller.dart';
import '../libbi_room_opening.dart';
import 'widgets/room_composer.dart';
import 'widgets/room_header.dart';
import 'widgets/room_message.dart';
import 'widgets/room_start.dart';

/// The room in which the reader and Libbi talk about a book.
class AssistantChatView extends StatefulWidget {
  const AssistantChatView({super.key});

  @override
  State<AssistantChatView> createState() => _AssistantChatViewState();
}

class _AssistantChatViewState extends State<AssistantChatView> {
  final _tag = UniqueKey().toString();
  late final AssistantChatController _controller;

  @override
  void initState() {
    super.initState();
    final opening = Get.arguments;
    _controller = Get.put(
      AssistantChatController(
        opening: opening is LibbiRoomOpening ? opening : const LibbiRoomOpening(),
        repository: AssistantRepository(Get.find()),
        annotations: AnnotationRepository(Get.find()),
        auth: Get.find(),
        language: Get.find(),
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<AssistantChatController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read above the Scaffold, which hides the keyboard from the page below it.
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.card,
        body: Obx(() {
          final room = _controller.room.value;
          // A quiz answer colors the bar of the book, a chat without one the bar of Readora.
          final color = room?.book == null ? AppColors.primary : CoverTint.deep(room!.color);

          return Stack(
            children: [
              Positioned.fill(
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 240),
                  color: color,
                  child: const AppBookPattern(
                    color: Colors.transparent,
                    patternColor: Color(0x12FFFFFF),
                    child: SizedBox.expand(),
                  ),
                ),
              ),
              Column(
                children: [
                  RoomHeader(controller: _controller, isTyping: isTyping),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                      // A tap on the talk closes the keyboard, so the answer can be read in full.
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                        child: ColoredBox(
                          color: AppColors.background,
                          child: SizedBox.expand(child: _content(room)),
                        ),
                      ),
                    ),
                  ),
                  RoomComposer(controller: _controller, isTyping: isTyping),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _content(LibbiRoom? room) {
    final error = _controller.error.value;

    if (room == null) {
      return error == null
          ? const _Skeleton()
          : Center(
              child: SingleChildScrollView(
                child: AppLoadError(message: error, onRetry: _controller.load),
              ),
            );
    }

    if (_controller.messages.isEmpty && !_controller.isSending) {
      return RoomStart(controller: _controller, room: room);
    }

    return _Messages(controller: _controller);
  }
}

class _Messages extends StatelessWidget {
  const _Messages({required this.controller});

  final AssistantChatController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pending = controller.pending.value;
      final messages = controller.messages;
      final waiting = pending == null ? 0 : 2;

      // Newest first, so the room opens at its end and stays there.
      return ListView.builder(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: messages.length + waiting,
        itemBuilder: (context, index) {
          if (index < waiting) {
            return index == 0 ? const LibbiTyping() : ReaderBubble(text: pending!);
          }

          final position = messages.length - 1 - (index - waiting);
          final message = messages[position];

          if (message.isFromReader) {
            return ReaderBubble(text: message.content);
          }

          return LibbiAnswer(
            key: ValueKey(message.id),
            controller: controller,
            message: message,
            // What the reader answered to the question of this message.
            answer:
                messages.elementAtOrNull(position + 1)?.content ?? (position == messages.length - 1 ? pending : null),
            isAnswerCorrect: messages.elementAtOrNull(position + 2)?.quiz?.isCorrect,
            isLast: position == messages.length - 1 && pending == null,
          );
        },
      );
    });
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat ruang'.tr,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Align(alignment: Alignment.centerRight, child: AppSkeleton(width: 200, height: 46, radius: 20)),
            AppSkeleton(width: 280, height: 110, radius: 20),
            Align(alignment: Alignment.centerRight, child: AppSkeleton(width: 150, height: 46, radius: 20)),
            AppSkeleton(width: 260, height: 80, radius: AppRadius.lg),
          ],
        ),
      ),
    );
  }
}
