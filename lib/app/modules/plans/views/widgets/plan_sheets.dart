import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../controllers/plans_controller.dart';

abstract final class PlanSheets {
  static Future<void> askCoupon(PlansController controller) => AppSheet.show<void>(
    title: 'Kode kupon'.tr,
    builder: (_) => _CouponForm(controller: controller),
  );
}

class _CouponForm extends StatefulWidget {
  const _CouponForm({required this.controller});

  final PlansController controller;

  @override
  State<_CouponForm> createState() => _CouponFormState();
}

class _CouponFormState extends State<_CouponForm> {
  final _code = TextEditingController();
  String? _error;
  bool _isChecking = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();

    if (code.isEmpty || _isChecking) {
      setState(() => _error = code.isEmpty ? 'Isi kodenya dulu.'.tr : _error);

      return;
    }

    setState(() {
      _isChecking = true;
      _error = null;
    });

    final message = await widget.controller.applyCoupon(code);

    if (!mounted) {
      return;
    }

    if (message == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isChecking = false;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppTextField(
          controller: _code,
          hint: 'Kode kupon'.tr,
          errorText: _error,
          maxLength: 40,
          textCapitalization: TextCapitalization.characters,
          onSubmitted: (_) => _submit(),
        ),
        AppButton(label: 'Pakai kupon'.tr, size: AppButtonSize.lg, isLoading: _isChecking, onPressed: _submit),
      ],
    );
  }
}
