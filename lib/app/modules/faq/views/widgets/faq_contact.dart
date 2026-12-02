import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../controllers/faq_controller.dart';

/// The card at the bottom of the help page that opens the contacts. Hidden
/// when the admin filled in none.
class FaqContactCard extends StatelessWidget {
  const FaqContactCard({super.key, required this.controller});

  final FaqController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Obx(() {
      final contacts = _contacts(controller);

      if (contacts.isEmpty) {
        return const SizedBox.shrink();
      }

      return SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Semantics(
            button: true,
            child: Material(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _showContacts(contacts),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      const AppLibbi(size: 38),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Belum terjawab?'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: AppColors.foreground),
                            ),
                            Text(
                              'Hubungi kami'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  List<(IconData, String, String)> _contacts(FaqController controller) {
    final site = controller.site.settings.value;

    return [
      if (site.contactEmail case final email?) (Iconsax.sms, 'Email'.tr, email),
      if (site.contactPhone case final phone?) (Iconsax.call, 'Telepon'.tr, phone),
      if (site.whatsapp case final whatsapp?) (Iconsax.message, 'WhatsApp', whatsapp),
    ];
  }

  Future<void> _showContacts(List<(IconData, String, String)> contacts) {
    return AppSheet.show<void>(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionTitle(title: 'Hubungi kami'.tr, note: 'Ketuk untuk menyalin'.tr),
          for (final (index, (icon, label, value)) in contacts.indexed)
            _ContactRow(
              icon: icon,
              label: label,
              value: value,
              isFirst: index == 0,
              onTap: () {
                Navigator.of(context).pop();
                controller.copy(value);
              },
            ),
        ],
      ),
    );
  }
}

/// A way to reach Readora that is copied when tapped.
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isFirst,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: isFirst ? null : const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Semantics(
        button: true,
        label: '$label: $value',
        hint: 'Ketuk untuk menyalin'.tr,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppRadius.mdAll),
                  child: Icon(icon, size: 20, color: AppColors.onAccent),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Iconsax.copy, size: 18, color: AppColors.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
