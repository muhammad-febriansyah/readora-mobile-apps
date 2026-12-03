import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/app_toast.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers/api_exception.dart';
import '../../../../data/repositories/account_repository.dart';

abstract final class OrderLabels {
  static String status(String status) => switch (status) {
    'paid' => 'Lunas'.tr,
    'pending' => 'Menunggu pembayaran'.tr,
    'failed' => 'Gagal'.tr,
    'expired' => 'Kedaluwarsa'.tr,
    'refunded' => 'Dana dikembalikan'.tr,
    _ => status,
  };

  static String refund(String status) => switch (status) {
    'pending' => 'Refund diproses'.tr,
    'approved' => 'Refund disetujui'.tr,
    'rejected' => 'Refund ditolak'.tr,
    _ => status,
  };

  static AppBadgeVariant variant(String status) => switch (status) {
    'paid' => AppBadgeVariant.success,
    'pending' => AppBadgeVariant.warning,
    'failed' || 'expired' => AppBadgeVariant.danger,
    _ => AppBadgeVariant.neutral,
  };

  static AppBadgeVariant refundVariant(String status) => switch (status) {
    'pending' => AppBadgeVariant.warning,
    'approved' => AppBadgeVariant.info,
    'rejected' => AppBadgeVariant.danger,
    _ => AppBadgeVariant.neutral,
  };
}

/// Asks why, then requests the refund. True when the server accepted it.
abstract final class RefundSheet {
  static Future<bool> show(int orderId) async =>
      await AppSheet.show<bool>(
        title: 'Ajukan refund'.tr,
        builder: (_) => _Form(orderId: orderId),
      ) ??
      false;
}

class _Form extends StatefulWidget {
  const _Form({required this.orderId});

  final int orderId;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static const _minLength = 10;

  final _reason = TextEditingController();
  String? _error;
  bool _isSending = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason.text.trim();

    if (reason.length < _minLength) {
      setState(() => _error = 'Tulis minimal @count huruf.'.trParams({'count': '$_minLength'}));

      return;
    }

    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      await AccountRepository(Get.find()).requestRefund(widget.orderId, reason);
      AppToast.success('Refund diajukan'.tr, message: 'Admin akan memeriksanya.'.tr);

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _error = exception.fieldErrors['reason'] ?? exception.fieldErrors['order'] ?? exception.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AppTextField(
          controller: _reason,
          label: 'Alasan refund'.tr,
          hint: 'Ceritakan kenapa kamu ingin refund'.tr,
          errorText: _error,
          maxLines: 4,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
        ),
        AppAlert(
          title: 'Membership berakhir kalau refund disetujui'.tr,
          description: 'Termasuk untuk anggota keluarga yang kamu undang.'.tr,
        ),
        AppButton(label: 'Kirim pengajuan'.tr, size: AppButtonSize.lg, isLoading: _isSending, onPressed: _submit),
      ],
    );
  }
}
