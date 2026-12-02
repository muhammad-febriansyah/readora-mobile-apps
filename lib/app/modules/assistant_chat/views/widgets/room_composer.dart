import 'package:get/get.dart' show Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/libbi.dart';
import '../../controllers/assistant_chat_controller.dart';

/// Where the reader writes, or the invitation to become a member.
class RoomComposer extends StatelessWidget {
  const RoomComposer({super.key, required this.controller, this.isTyping = false});

  final AssistantChatController controller;

  /// The keyboard is open; the note under the field waits until it closes.
  final bool isTyping;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.status.value;

      if (status == null) {
        return const SizedBox.shrink();
      }

      if (!controller.isMember) {
        return AppBottomBar(
          child: AppButton(
            label: 'Lihat paket untuk berdiskusi'.tr,
            icon: Iconsax.crown_1,
            size: AppButtonSize.lg,
            isExpanded: true,
            onPressed: controller.openPlans,
          ),
        );
      }

      if (!status.isAvailable) {
        return AppBottomBar(
          child: Text(
            'Libbi belum tersedia. Coba lagi nanti.'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
        );
      }

      return AppBottomBar(
        child: _Field(controller: controller, usage: status.usage, isTyping: isTyping),
      );
    });
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.usage, required this.isTyping});

  final AssistantChatController controller;
  final LibbiUsage usage;
  final bool isTyping;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final left = usage.remainingToday > 0
        ? '@count pesan lagi hari ini.'.trParams({'count': '${usage.remainingToday}'})
        : usage.paidMessages > 0
        ? 'Memakai token, cukup untuk @count pesan.'.trParams({'count': '${usage.paidMessages}'})
        : 'Pesan hari ini habis, terisi lagi besok.'.tr;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            Expanded(
              child: Obx(
                () => AppTextArea(
                  controller: controller.text,
                  isEnabled: usage.canAsk,
                  hint: switch (controller.mode.value) {
                    LibbiMode.ask => 'Tulis pertanyaan'.tr,
                    LibbiMode.apply => 'Ceritakan keadaanmu'.tr,
                    LibbiMode.quiz => 'Tulis jawabanmu'.tr,
                    LibbiMode.debate => 'Tulis pendapatmu'.tr,
                  },
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller.text,
              builder: (context, value, _) => Obx(() {
                // Read first: an Obx must always read something.
                final isSending = controller.isSending;
                final canSend = !isSending && usage.canAsk && value.text.trim().isNotEmpty;

                return Opacity(
                  opacity: canSend ? 1 : 0.4,
                  child: IconButton(
                    onPressed: canSend ? controller.submit : null,
                    tooltip: 'Kirim'.tr,
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(48),
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Iconsax.arrow_up_2, size: 20, color: AppColors.onPrimary),
                  ),
                );
              }),
            ),
          ],
        ),
        // The note waits until the keyboard closes, to leave room for the message.
        if (!isTyping) ...[
          const SizedBox(height: 7),
          Text(
            '$left ${'Libbi bisa keliru, cek lagi isi bukunya.'.tr}',
            textAlign: TextAlign.center,
            style: text.labelSmall?.copyWith(color: AppColors.mutedForeground),
          ),
          // Once the free messages are used, the tokens are what is left.
          if (usage.remainingToday == 0)
            AppButton(
              label: 'Lihat token Libbi'.tr,
              icon: Iconsax.coin,
              variant: AppButtonVariant.link,
              size: AppButtonSize.sm,
              onPressed: controller.openTokens,
            ),
        ],
      ],
    );
  }
}

/// Grows up to five lines while the reader writes.
class AppTextArea extends StatelessWidget {
  const AppTextArea({super.key, required this.controller, required this.hint, this.isEnabled = true});

  final TextEditingController controller;
  final String hint;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return TextField(
      controller: controller,
      enabled: isEnabled,
      minLines: 1,
      maxLines: 5,
      maxLength: AssistantChatController.maxLength,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      style: text.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
        counterText: '',
        isDense: true,
        filled: true,
        fillColor: AppColors.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
