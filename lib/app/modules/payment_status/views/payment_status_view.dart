import 'package:flutter/services.dart';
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

/// One color for the whole screen, so the state reads at a glance.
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

      return _StatusScreen(controller: controller, order: order, look: _Look.of(order, controller.membershipEndsAt));
    });
  }
}

/// Colors, words, and buttons of one state.
class _Look {
  const _Look({
    required this.colors,
    required this.button,
    required this.icon,
    required this.title,
    required this.message,
  });

  factory _Look.of(PaymentOrder order, DateTime? endsAt) => switch (order.status) {
    PaymentOrderStatus.pending => _Look(
      colors: _amber,
      button: const Color(0xFFB45309),
      icon: Iconsax.timer_1,
      title: 'Menunggu pembayaranmu'.tr,
      message: 'Selesaikan di halaman SingaPay. Status di sini berubah sendiri.'.tr,
    ),
    PaymentOrderStatus.paid when order.isTopUp => _Look(
      colors: _green,
      button: AppColors.primary,
      icon: Iconsax.coin,
      title: 'Token sudah masuk'.tr,
      message: '@count token sudah masuk ke saldomu.'.trParams({'count': '${order.tokens ?? 0}'}),
    ),
    PaymentOrderStatus.paid => _Look(
      colors: _green,
      button: AppColors.primary,
      icon: Iconsax.tick_circle,
      title: 'Selamat, kamu anggota!'.tr,
      message: endsAt == null
          ? '@plan sudah aktif. Semua ringkasan, audio, dan Libbi sudah terbuka.'.trParams({'plan': order.name})
          : '@plan aktif sampai @date. Semua ringkasan, audio, dan Libbi sudah terbuka.'.trParams({
              'plan': order.name,
              'date': DateText.dayMonthYear(endsAt),
            }),
    ),
    PaymentOrderStatus.failed => _Look(
      colors: _red,
      button: const Color(0xFFDC2626),
      icon: Iconsax.danger,
      title: 'Pembayaran gagal'.tr,
      message: 'Tidak ada yang berubah di akunmu. Coba lagi, atau pakai cara bayar lain.'.tr,
    ),
    PaymentOrderStatus.expired => _Look(
      colors: _grey,
      button: const Color(0xFF374151),
      icon: Iconsax.timer_pause,
      title: 'Waktu pembayaran habis'.tr,
      message: 'Pesanan ini ditutup. Kamu bisa memilih paket lagi kapan saja.'.tr,
    ),
    PaymentOrderStatus.refunded => _Look(
      colors: _grey,
      button: const Color(0xFF374151),
      icon: Iconsax.money_recive,
      title: 'Sudah direfund'.tr,
      message: 'Dana pesanan ini sudah dikembalikan.'.tr,
    ),
  };

  static const _amber = [Color(0xFFD97706), Color(0xFF92400E)];
  static const _green = [Color(0xFF0A7A54), Color(0xFF013D29)];
  static const _red = [Color(0xFFE05252), Color(0xFF991B1B)];
  static const _grey = [Color(0xFF6B7280), Color(0xFF374151)];

  final List<Color> colors;

  /// The main button, darker than the screen so it stands out on white.
  final Color button;
  final IconData icon;
  final String title;
  final String message;
}

class _StatusScreen extends StatelessWidget {
  const _StatusScreen({required this.controller, required this.order, required this.look});

  final PaymentStatusController controller;
  final PaymentOrder order;
  final _Look look;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const white = AppColors.onPrimary;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: look.colors.last,
        body: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: look.colors,
                  ),
                ),
                child: const AppBookPattern(
                  color: Colors.transparent,
                  patternColor: Color(0x17FFFFFF),
                  child: SizedBox.expand(),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppRoundButton(
                        tooltip: 'Tutup'.tr,
                        onTap: controller.close,
                        child: const Icon(Iconsax.close_circle, size: 20, color: white),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                        child: Column(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                color: white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: white.withValues(alpha: 0.07), spreadRadius: 14)],
                              ),
                              child: Icon(look.icon, size: 52, color: white),
                            ),
                            const SizedBox(height: 34),
                            Semantics(
                              header: true,
                              liveRegion: true,
                              child: Text(
                                look.title,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 28,
                                  height: 1.25,
                                  fontWeight: FontWeight.w600,
                                  color: white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              look.message,
                              textAlign: TextAlign.center,
                              style: text.bodyMedium?.copyWith(color: white.withValues(alpha: 0.88), height: 1.55),
                            ),
                            if (order.status == PaymentOrderStatus.pending && order.expiresAt != null) ...[
                              const SizedBox(height: 18),
                              _Countdown(controller: controller, expiresAt: order.expiresAt!),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _Sheet(controller: controller, order: order, look: look),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.controller, required this.expiresAt});

  final PaymentStatusController controller;
  final DateTime expiresAt;

  static String _clock(Duration left) {
    String two(int value) => '$value'.padLeft(2, '0');

    return '${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    const white = AppColors.onPrimary;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(color: white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
          child: Obx(
            () => Text(
              _clock(controller.timeLeft),
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sebelum @date, @time'.trParams({'date': DateText.dayMonth(expiresAt), 'time': DateText.time(expiresAt)}),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: white.withValues(alpha: 0.8)),
        ),
      ],
    );
  }
}

/// The order and what to do next, on white.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.controller, required this.order, required this.look});

  final PaymentStatusController controller;
  final PaymentOrder order;
  final _Look look;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (label, icon, action) = switch (order.status) {
      PaymentOrderStatus.pending => (
        'Buka halaman pembayaran'.tr,
        Iconsax.export_3,
        order.paymentUrl == null ? null : controller.openPayment,
      ),
      PaymentOrderStatus.paid when order.isTopUp => ('Kembali'.tr, null, controller.close),
      PaymentOrderStatus.paid => ('Mulai membaca'.tr, Iconsax.book_1, controller.startReading),
      PaymentOrderStatus.failed => ('Coba bayar lagi'.tr, Iconsax.refresh, controller.tryAgain),
      PaymentOrderStatus.expired => (
        order.isTopUp ? 'Pilih token lagi'.tr : 'Pilih paket lagi'.tr,
        Iconsax.refresh,
        controller.tryAgain,
      ),
      PaymentOrderStatus.refunded => ('Lihat pesanan'.tr, Iconsax.receipt_2, controller.openOrders),
    };

    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  '${order.name} · ${order.number}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                ),
              ),
              Text(Rupiah.format(order.total), style: text.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(
            label: label,
            icon: icon,
            color: look.button,
            size: AppButtonSize.lg,
            isExpanded: true,
            onPressed: action,
          ),
          const SizedBox(height: 4),
          switch (order.status) {
            PaymentOrderStatus.pending => Obx(
              () => AppButton(
                label: 'Cek status sekarang'.tr,
                variant: AppButtonVariant.link,
                color: look.button,
                isExpanded: true,
                isLoading: controller.isChecking.value,
                onPressed: controller.check,
              ),
            ),
            PaymentOrderStatus.failed => AppButton(
              label: 'Hubungi bantuan'.tr,
              variant: AppButtonVariant.link,
              color: look.button,
              isExpanded: true,
              onPressed: controller.openHelp,
            ),
            PaymentOrderStatus.refunded => const SizedBox.shrink(),
            _ => AppButton(
              label: 'Lihat pesanan'.tr,
              variant: AppButtonVariant.link,
              color: look.button,
              isExpanded: true,
              onPressed: controller.openOrders,
            ),
          },
        ],
      ),
    );
  }
}
