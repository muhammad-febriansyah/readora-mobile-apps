import 'package:get/get.dart' show Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/utils/rupiah.dart';
import '../../../../data/models/account.dart';

enum _StepState { done, failed, waiting }

typedef _Step = ({String title, DateTime? time, _StepState state});

/// The order in a sheet: what was bought, every status it went through, and the price.
class OrderDetail extends StatelessWidget {
  const OrderDetail({super.key, required this.order});

  final OrderItem order;

  /// Built from the status the API sends. A step without a time has not happened yet.
  static List<_Step> _steps(OrderItem order) {
    final refund = order.refundStatus;
    final requestedAt = order.refund?.requestedAt;
    final processedAt = order.refund?.processedAt;
    final refundedAt = order.refund?.refundedAt;

    return [
      (title: 'Pesanan dibuat'.tr, time: order.createdAt, state: _StepState.done),
      switch (order.status) {
        'failed' => (title: 'Pembayaran gagal'.tr, time: null, state: _StepState.failed),
        'expired' => (title: 'Kedaluwarsa'.tr, time: null, state: _StepState.failed),
        'pending' => (title: 'Menunggu pembayaran'.tr, time: null, state: _StepState.waiting),
        _ => (title: 'Dibayar'.tr, time: order.paidAt, state: _StepState.done),
      },
      if (refund != null) (title: 'Refund diajukan'.tr, time: requestedAt, state: _StepState.done),
      if (refund == 'pending') (title: 'Refund diproses'.tr, time: null, state: _StepState.waiting),
      if (refund == 'approved') (title: 'Refund disetujui'.tr, time: processedAt, state: _StepState.done),
      if (refund == 'rejected') (title: 'Refund ditolak'.tr, time: processedAt, state: _StepState.failed),
      if (refund == 'approved' || order.status == 'refunded')
        (
          title: 'Dana dikembalikan'.tr,
          time: refundedAt,
          state: order.status == 'refunded' || refundedAt != null ? _StepState.done : _StepState.waiting,
        ),
    ];
  }

  /// A note on what the refund means, or null when there is nothing to add.
  static String? _note(OrderItem order) => switch (order.refundStatus) {
    'pending' => 'Admin akan memeriksanya.'.tr,
    'approved' =>
      '${'Membership berakhir karena refund disetujui.'.tr} ${'Termasuk untuk anggota keluarga yang kamu undang.'.tr}',
    'rejected' => switch (order.refund?.adminNote) {
      final reason? => 'Alasan penolakan: @reason'.trParams({'reason': reason}),
      null => null,
    },
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final steps = _steps(order);
    final note = _note(order);
    // A rejection reads as a problem, everything else as information.
    final (noteSurface, onNote) = order.refundStatus == 'rejected'
        ? (AppColors.error, AppColors.onError)
        : (AppColors.info, AppColors.onInfo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Header(order: order),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.lgAll),
          child: Column(
            children: [
              for (final (index, step) in steps.indexed) _StepRow(step: step, isLast: index == steps.length - 1),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.lgAll),
          child: Column(
            spacing: 10,
            children: [
              for (final (label, value, isTotal) in [
                ('Harga'.tr, Rupiah.format(order.subtotal), false),
                if (order.discount > 0) ('Potongan'.tr, '-${Rupiah.format(order.discount)}', false),
                ('Total'.tr, Rupiah.format(order.total), true),
              ])
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    Text(label, style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground)),
                    Expanded(
                      child: Text(value, textAlign: TextAlign.end, style: isTotal ? text.titleSmall : text.bodyMedium),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (note != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: noteSurface, borderRadius: AppRadius.lgAll),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(Iconsax.info_circle, size: 20, color: onNote),
                Expanded(
                  child: Text(note, style: text.bodySmall?.copyWith(color: onNote, height: 1.5)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final OrderItem order;

  @override
  Widget build(BuildContext context) {
    final heading = GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.onPrimary);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        borderRadius: AppRadius.heroAll,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            order.number,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.8)),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 12,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(order.name, style: heading.copyWith(fontSize: 20, height: 1.3)),
                ),
              ),
              Text(Rupiah.format(order.total), style: heading.copyWith(fontSize: 18, height: 1.3)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.isLast});

  final _Step step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final time = step.time;
    final (color, icon) = switch (step.state) {
      _StepState.done => (AppColors.primary, Icons.check_rounded),
      _StepState.failed => (AppColors.destructive, Icons.close_rounded),
      _StepState.waiting => (AppColors.mutedForeground, null),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: step.state == _StepState.waiting ? AppColors.card : color,
                  shape: BoxShape.circle,
                  border: Border.all(color: step.state == _StepState.waiting ? AppColors.border : color, width: 2),
                ),
                child: icon == null ? null : Icon(icon, size: 14, color: AppColors.onPrimary),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: AppColors.primary.withValues(alpha: 0.2))),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: text.titleSmall?.copyWith(
                      color: step.state == _StepState.waiting ? AppColors.mutedForeground : AppColors.foreground,
                      fontWeight: step.state == _StepState.waiting ? FontWeight.w500 : FontWeight.w600,
                    ),
                  ),
                  if (time != null)
                    Text(
                      '${DateText.dayMonthYear(time)}, ${DateText.time(time)}',
                      style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
