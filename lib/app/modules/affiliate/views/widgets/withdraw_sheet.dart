import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/rupiah.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/affiliate.dart';
import '../../controllers/affiliate_controller.dart';

/// Asks for the amount and the bank account. Nothing of it stays on the phone.
abstract final class WithdrawSheet {
  static Future<void> show(AffiliateController controller, AffiliateAccount account) => AppSheet.show<void>(
    title: 'Tarik saldo'.tr,
    builder: (_) => _Form(controller: controller, account: account),
  );
}

class _Form extends StatefulWidget {
  const _Form({required this.controller, required this.account});

  final AffiliateController controller;
  final AffiliateAccount account;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _amount = TextEditingController(text: '${widget.account.available}');
  final _bank = TextEditingController();
  final _number = TextEditingController();
  final _holder = TextEditingController();
  var _errors = <String, String>{};
  bool _isSending = false;

  @override
  void dispose() {
    for (final field in [_amount, _bank, _number, _holder]) {
      field.dispose();
    }

    super.dispose();
  }

  Future<void> _submit() async {
    final account = widget.account;
    final amount = int.tryParse(_amount.text.replaceAll(RegExp('[^0-9]'), '')) ?? 0;
    final errors = <String, String>{
      if (amount < account.minimumWithdrawal)
        'amount': 'Penarikan minimal @amount.'.trParams({'amount': Rupiah.format(account.minimumWithdrawal)})
      else if (amount > account.available)
        'amount': 'Saldo tidak cukup.'.tr,
      if (_bank.text.trim().isEmpty) 'bank_name': 'Isi nama bank.'.tr,
      if (!RegExp(r'^[0-9]{6,24}$').hasMatch(_number.text.trim()))
        'account_number': 'Nomor rekening 6 sampai 24 angka.'.tr,
      if (_holder.text.trim().isEmpty) 'account_holder': 'Isi nama pemilik rekening.'.tr,
    };

    if (errors.isNotEmpty) {
      setState(() => _errors = errors);

      return;
    }

    setState(() {
      _isSending = true;
      _errors = {};
    });

    final refused = await widget.controller.withdraw(
      amount: amount,
      bank: _bank.text.trim(),
      accountNumber: _number.text.trim(),
      holder: _holder.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (refused == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isSending = false;
        _errors = refused;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            'Bisa ditarik @amount'.trParams({'amount': Rupiah.format(widget.account.available)}),
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
          AppTextField(
            controller: _amount,
            label: 'Jumlah (Rp)'.tr,
            errorText: _errors['amount'],
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
          ),
          AppTextField(
            controller: _bank,
            label: 'Bank'.tr,
            hint: 'Contoh: BCA'.tr,
            errorText: _errors['bank_name'],
            maxLength: 60,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.characters,
          ),
          AppTextField(
            controller: _number,
            label: 'Nomor rekening'.tr,
            hint: 'Angka saja'.tr,
            errorText: _errors['account_number'],
            maxLength: 24,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
          ),
          AppTextField(
            controller: _holder,
            label: 'Nama pemilik'.tr,
            hint: 'Sesuai buku tabungan'.tr,
            errorText: _errors['account_holder'],
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const Icon(Iconsax.info_circle, size: 18, color: AppColors.mutedForeground),
              Expanded(
                child: Text(
                  'Admin mentransfer secara manual. Pastikan nomor dan nama benar.'.tr,
                  style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                ),
              ),
            ],
          ),
          AppButton(label: 'Ajukan penarikan'.tr, size: AppButtonSize.lg, isLoading: _isSending, onPressed: _submit),
        ],
      ),
    );
  }
}
