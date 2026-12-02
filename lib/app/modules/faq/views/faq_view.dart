import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/simple_html.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../controllers/faq_controller.dart';

class FaqView extends GetView<FaqController> {
  const FaqView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppGreenPage(
      greenHeight: 130,
      onRefresh: controller.reload,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AppPageBar(title: 'Bantuan'.tr),
      ),
      children: [
        AppPagedCard<FaqItem>(
          controller: controller,
          empty: AppEmptyState(
            icon: Iconsax.message_question,
            title: 'Belum ada pertanyaan umum'.tr,
            description: 'Hubungi kami lewat kontak di bawah.'.tr,
          ),
          itemBuilder: (item, isLast) => Obx(() {
            final isOpen = controller.openId.value == item.id;

            return Semantics(
              button: true,
              expanded: isOpen,
              child: InkWell(
                onTap: () => controller.toggle(item),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: AnimatedSize(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    curve: Curves.easeOutCubic,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        Row(
                          spacing: 12,
                          children: [
                            Expanded(child: Text(item.question, style: text.titleSmall)),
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
        ),
        Obx(() {
          final site = controller.site.settings.value;
          final contacts = [
            (Iconsax.sms, 'Email'.tr, site.contactEmail),
            (Iconsax.message, 'WhatsApp', site.whatsapp),
            (Iconsax.call, 'Telepon'.tr, site.contactPhone),
          ];

          if (contacts.every((contact) => contact.$3 == null)) {
            return const SizedBox.shrink();
          }

          return AppPageCard(
            top: 12,
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: AppSectionTitle(title: 'Hubungi kami'.tr, note: 'Ketuk untuk menyalin'.tr),
                ),
                for (final (icon, label, value) in contacts)
                  if (value != null)
                    AppMenuTile(icon: icon, label: '$label: $value', onTap: () => controller.copy(value)),
              ],
            ),
          );
        }),
      ],
    );
  }
}
