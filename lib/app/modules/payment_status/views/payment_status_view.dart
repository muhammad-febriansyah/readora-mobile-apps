import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/payment_order.dart';
import '../controllers/payment_status_controller.dart';

class PaymentStatusView extends GetView<PaymentStatusController> {
  const PaymentStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final order = controller.order.value;
      final error = controller.error.value;

      if (order == null) {
        return AppGreenPage(
          greenHeight: 130,
          header: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: AppPageBar(title: 'Status pembayaran'.tr),
          ),
          children: [
            AppPageCard(
              minHeight: 280,
              child: error == null ? const AppLoadingMore() : AppLoadError(message: error, onRetry: controller.check),
            ),
          ],
        );
      }

      return order.status == PaymentOrderStatus.pending
          ? _Waiting(controller: controller, order: order)
          : _Result(controller: controller, order: order);
    });
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.controller, required this.order});

  final PaymentStatusController controller;
  final PaymentOrder order;

  static String _clock(Duration left) {
    String two(int value) => '$value'.padLeft(2, '0');

    return '${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final white = AppColors.onPrimary;
    final expiresAt = order.expiresAt;

    return AppGreenPage(
      greenHeight: 330,
      onRefresh: () async {
        await controller.check();

        return controller.error.value == null;
      },
      header: AppPageBar(title: 'Status pembayaran'.tr, icon: Iconsax.close_circle),
      bottomBar: AppBottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            AppButton(
              label: 'Buka halaman pembayaran'.tr,
              icon: Iconsax.export_3,
              size: AppButtonSize.lg,
              isExpanded: true,
              onPressed: order.paymentUrl == null ? null : controller.openPayment,
            ),
            Obx(
              () => AppButton(
                label: 'Cek status sekarang'.tr,
                variant: AppButtonVariant.link,
                isExpanded: true,
                isLoading: controller.isChecking.value,
                onPressed: controller.check,
              ),
            ),
          ],
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: white.withValues(alpha: 0.14), shape: BoxShape.circle),
                child: Icon(Iconsax.clock, size: 30, color: white),
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  'Menunggu pembayaran'.tr,
                  style: GoogleFonts.poppins(fontSize: 23, fontWeight: FontWeight.w600, color: white),
                ),
              ),
              if (expiresAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Selesaikan sebelum @date, @time'.trParams({
                    'date': DateText.dayMonth(expiresAt),
                    'time': DateText.time(expiresAt),
                  }),
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 10),
                Obx(
                  () => Text(
                    _clock(controller.timeLeft),
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: white,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        AppPageCard(child: _Summary(order: order, note: true)),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.order, this.note = false});

  final PaymentOrder order;
  final bool note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.mutedForeground);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final (label, value) in [('Nomor pesanan'.tr, order.number), (order.name, Rupiah.format(order.total))])
          Row(
            spacing: 12,
            children: [
              Expanded(child: Text(label, style: muted)),
              Text(value, style: text.titleSmall),
            ],
          ),
        if (note)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                const Icon(Iconsax.refresh, size: 17, color: AppColors.primary),
                Expanded(
                  child: Text('Status diperbarui otomatis saat kamu kembali ke aplikasi.'.tr, style: text.bodySmall),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Paid, expired, failed, or refunded.
class _Result extends StatelessWidget {
  const _Result({required this.controller, required this.order});

  final PaymentStatusController controller;
  final PaymentOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isPaid = order.status == PaymentOrderStatus.paid;
    final (icon, title, message) = switch (order.status) {
      PaymentOrderStatus.paid when order.isTopUp => (
        Iconsax.tick_circle,
        'Pembayaran berhasil'.tr,
        '@count token sudah masuk ke saldomu.'.trParams({'count': '${order.tokens ?? 0}'}),
      ),
      PaymentOrderStatus.paid => (
        Iconsax.tick_circle,
        'Pembayaran berhasil'.tr,
        '@plan sudah aktif. Semua ringkasan, audio, dan Libbi sudah terbuka.'.trParams({'plan': order.name}),
      ),
      PaymentOrderStatus.expired => (
        Iconsax.timer_pause,
        'Waktu pembayaran habis'.tr,
        'Pesanan ini ditutup. Kamu bisa memilih paket lagi kapan saja.'.tr,
      ),
      PaymentOrderStatus.refunded => (
        Iconsax.money_recive,
        'Sudah direfund'.tr,
        'Dana pesanan ini sudah dikembalikan.'.tr,
      ),
      _ => (Iconsax.close_circle, 'Pembayaran gagal'.tr, 'Pembayaran tidak berhasil. Kamu bisa mencoba lagi.'.tr),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 520,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.accent, AppColors.background],
                ),
              ),
              child: AppBookPattern(
                color: Colors.transparent,
                patternColor: Color(0x12016040),
                child: SizedBox.expand(),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: isPaid ? AppColors.primary : AppColors.card,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 40, color: isPaid ? AppColors.onPrimary : AppColors.mutedForeground),
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground, height: 1.6),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22)),
                      child: _Summary(order: order),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            if (isPaid)
              AppButton(
                label: order.isTopUp ? 'Kembali'.tr : 'Mulai membaca'.tr,
                icon: order.isTopUp ? null : Iconsax.book_1,
                size: AppButtonSize.lg,
                isExpanded: true,
                onPressed: order.isTopUp ? controller.close : controller.startReading,
              )
            else if (order.status != PaymentOrderStatus.refunded)
              AppButton(
                label: order.isTopUp ? 'Pilih token lagi'.tr : 'Pilih paket lagi'.tr,
                size: AppButtonSize.lg,
                isExpanded: true,
                onPressed: controller.tryAgain,
              ),
            AppButton(
              label: 'Lihat pesanan'.tr,
              variant: AppButtonVariant.link,
              isExpanded: true,
              onPressed: controller.openOrders,
            ),
          ],
        ),
      ),
    );
  }
}
