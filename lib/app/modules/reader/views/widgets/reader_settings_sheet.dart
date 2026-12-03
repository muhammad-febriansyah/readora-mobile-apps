import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/reader_settings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../controllers/reader_controller.dart';
import 'reader_highlights_sheet.dart';
import 'reader_report_sheet.dart';

/// Size, font, spacing, and paper. The text behind the sheet changes at once.
abstract final class ReaderSettingsSheet {
  /// The [reader] adds what only makes sense next to its text.
  static Future<void> show(ReaderSettings settings, {ReaderController? reader}) async {
    final action = await AppSheet.show<VoidCallback>(
      title: 'Tampilan baca'.tr,
      builder: (context) => _Content(settings: settings, reader: reader),
    );
    settings.save();
    action?.call();
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.settings, required this.reader});

  final ReaderSettings settings;
  final ReaderController? reader;

  static const _fonts = {ReaderFont.poppins: 'Poppins', ReaderFont.lora: 'Lora', ReaderFont.system: 'Sistem'};

  static const _spacings = {ReaderSpacing.tight: 'Rapat', ReaderSpacing.medium: 'Sedang', ReaderSpacing.wide: 'Lega'};

  static const _papers = {
    ReaderPaper.white: 'Putih',
    ReaderPaper.cream: 'Krem',
    ReaderPaper.green: 'Hijau',
    ReaderPaper.night: 'Malam',
  };

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelLarge;

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Ukuran teks'.tr, style: label),
          Row(
            children: [
              _letter(15),
              Expanded(
                child: Slider(
                  value: settings.size.value,
                  min: ReaderSettings.minSize,
                  max: ReaderSettings.maxSize,
                  divisions: (ReaderSettings.maxSize - ReaderSettings.minSize).round(),
                  label: '${settings.size.value.round()}',
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.mutedSurface,
                  onChanged: (value) => settings.size.value = value,
                ),
              ),
              _letter(24),
            ],
          ),
          const SizedBox(height: 10),
          Text('Huruf'.tr, style: label),
          const SizedBox(height: 8),
          AppTabs(
            labels: [for (final name in _fonts.values) name.tr],
            selectedIndex: _fonts.keys.toList().indexOf(settings.font.value),
            onChanged: (index) => settings.font.value = _fonts.keys.elementAt(index),
          ),
          const SizedBox(height: 18),
          Text('Jarak baris'.tr, style: label),
          const SizedBox(height: 8),
          AppTabs(
            labels: [for (final name in _spacings.values) name.tr],
            selectedIndex: _spacings.keys.toList().indexOf(settings.spacing.value),
            onChanged: (index) => settings.spacing.value = _spacings.keys.elementAt(index),
          ),
          const SizedBox(height: 18),
          Text('Latar'.tr, style: label),
          const SizedBox(height: 8),
          Row(
            spacing: 10,
            children: [
              for (final MapEntry(key: paper, value: name) in _papers.entries)
                Expanded(
                  child: _PaperOption(
                    paper: paper,
                    name: name.tr,
                    isSelected: paper == settings.paper.value,
                    onTap: () => settings.paper.value = paper,
                  ),
                ),
            ],
          ),
          if (reader case final controller? when controller.summary.value != null) ...[
            const SizedBox(height: 18),
            const Divider(height: 1, color: AppColors.mutedSurface),
            const SizedBox(height: 6),
            _tile(
              context,
              Iconsax.brush_1,
              'Sorotanku'.tr,
              () => ReaderHighlightsSheet.show(controller),
              value: controller.highlights.all.isEmpty ? null : '${controller.highlights.all.length}',
            ),
            _tile(
              context,
              controller.isSaved.value ? Iconsax.archive_tick : Iconsax.archive_add,
              controller.isSaved.value ? 'Hapus dari simpanan'.tr : 'Simpan buku'.tr,
              controller.toggleSaved,
            ),
            _tile(context, Iconsax.flag, 'Laporkan ringkasan'.tr, () => ReaderReportSheet.show(controller)),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Runs after the sheet has closed, since it may open another one.
  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback action, {String? value}) =>
      AppMenuTile(icon: icon, label: label, value: value, onTap: () => Navigator.of(context).pop(action));

  Widget _letter(double size) => ExcludeSemantics(
    child: Text(
      'A',
      textScaler: TextScaler.noScaling,
      style: GoogleFonts.poppins(fontSize: size, fontWeight: FontWeight.w600, color: AppColors.foreground),
    ),
  );
}

class _PaperOption extends StatelessWidget {
  const _PaperOption({required this.paper, required this.name, required this.isSelected, required this.onTap});

  final ReaderPaper paper;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: Column(
        spacing: 7,
        children: [
          Material(
            color: paper.background,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.lgAll,
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 60,
                width: double.infinity,
                child: Center(
                  child: Text(
                    'Aa',
                    textScaler: TextScaler.noScaling,
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: paper.text),
                  ),
                ),
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.primary : AppColors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
