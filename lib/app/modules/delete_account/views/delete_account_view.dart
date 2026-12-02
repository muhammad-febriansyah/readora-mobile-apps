import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/delete_account_controller.dart';

/// Libbi shows what the reader would lose. Staying is the main button.
class DeleteAccountView extends GetView<DeleteAccountController> {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.card,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppRoundButton(
                  tooltip: 'Kembali'.tr,
                  background: AppColors.mutedSurface,
                  onTap: controller.stay,
                  child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.foreground),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                child: Obx(() {
                  final overview = controller.overview.value;
                  final name = controller.firstName;
                  final hasHistory = overview != null && (overview.completedCount > 0 || overview.highlightsCount > 0);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: AppLibbi(size: 96, background: AppColors.accent, color: AppColors.primary, isSad: true),
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        header: true,
                        child: Text(
                          name.isEmpty ? 'Yakin mau pergi?'.tr : 'Yakin mau pergi, @name?'.trParams({'name': name}),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 25,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasHistory
                            ? 'Kamu sudah menyelesaikan @books buku dan menyimpan @highlights sorotan. Semuanya ikut terhapus dan tidak bisa dikembalikan.'
                                  .trParams({
                                    'books': '${overview.completedCount}',
                                    'highlights': '${overview.highlightsCount}',
                                  })
                            : 'Koleksi, sorotan, catatan, riwayat baca, dan percakapan Libbi ikut terhapus dan tidak bisa dikembalikan.'
                                  .tr,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground, height: 1.6),
                      ),
                      if (overview?.membership case final membership?) ...[
                        const SizedBox(height: 14),
                        AppAlert(
                          title: 'Langganan @plan ikut berhenti'.trParams({'plan': membership.plan}),
                          description: membership.isOwner && membership.seats > 1
                              ? 'Anggota yang kamu undang juga kehilangan akses.'.tr
                              : 'Waktu yang tersisa tidak bisa dipindahkan ke akun lain.'.tr,
                          isDestructive: true,
                        ),
                      ],
                      if (hasHistory) ...[
                        const SizedBox(height: 20),
                        _Numbers(
                          items: [
                            ('${overview.completedCount}', 'buku selesai'.tr),
                            ('${overview.highlightsCount}', 'sorotan'.tr),
                            ('${overview.streakDays}', 'hari streak'.tr),
                          ],
                        ),
                      ],
                      const SizedBox(height: 22),
                      AutofillGroup(
                        child: AppTextField(
                          controller: controller.password,
                          label: 'Kata sandi'.tr,
                          hint: 'Untuk memastikan ini kamu'.tr,
                          isRequired: true,
                          isFilled: true,
                          isPassword: true,
                          errorText: controller.passwordError.value,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) => controller.submit(),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              AppButton(
                label: 'Tetap di Readora'.tr,
                size: AppButtonSize.lg,
                isExpanded: true,
                onPressed: controller.isSubmitting.value ? null : controller.stay,
              ),
              _DeleteButton(isLoading: controller.isSubmitting.value, onPressed: controller.submit),
            ],
          ),
        ),
      ),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers({required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          for (final (value, label) in items)
            Expanded(
              child: MergeSemantics(
                child: Column(
                  children: [
                    Text(value, style: text.titleLarge?.copyWith(color: AppColors.primary)),
                    Text(label, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Red outline, so it does not compete with staying.
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppButtonSize.lg.height,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.destructive),
              )
            : const Icon(Iconsax.trash, size: 19),
        label: Text('Hapus akun'.tr),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.destructive,
          side: const BorderSide(color: Color(0xFFF4B4B4), width: 1.5),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
