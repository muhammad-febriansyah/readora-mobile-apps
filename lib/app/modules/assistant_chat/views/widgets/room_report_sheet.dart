import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/libbi.dart';
import '../../controllers/assistant_chat_controller.dart';

/// What is wrong with an answer.
abstract final class RoomReportSheet {
  static Future<void> show(AssistantChatController controller, LibbiMessage message) async {
    final report = await AppSheet.show<(String, String?)>(title: 'Laporkan jawaban'.tr, builder: (_) => const _Form());

    if (report != null) {
      await controller.report(message, reason: report.$1, note: report.$2);
    }
  }
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static const _reasons = {
    'wrong': 'Isinya salah',
    'inappropriate': 'Tidak pantas',
    'unhelpful': 'Tidak membantu',
    'other': 'Lainnya',
  };

  final _note = TextEditingController();
  String _reason = 'wrong';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(:key, :value) in _reasons.entries)
              AppChip(label: value.tr, isSelected: _reason == key, onTap: () => setState(() => _reason = key)),
          ],
        ),
        AppTextField(
          controller: _note,
          hint: 'Ceritakan apa yang salah'.tr,
          maxLines: 3,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
        ),
        AppAlert(
          title: 'Admin akan melihat jawaban ini'.tr,
          description: 'Termasuk pertanyaanmu sebelum jawaban ini. Pesan lain tidak ikut terkirim.'.tr,
        ),
        AppButton(
          label: 'Kirim laporan'.tr,
          size: AppButtonSize.lg,
          onPressed: () {
            final note = _note.text.trim();
            Navigator.of(context).pop((_reason, note.isEmpty ? null : note));
          },
        ),
      ],
    );
  }
}
