import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/account.dart';

/// The photo of a reader, or the first letter on a soft color picked from the name.
class LeaderboardAvatar extends StatelessWidget {
  const LeaderboardAvatar({super.key, required this.name, this.size = 36, this.ring, this.imageUrl});

  static const _palette = [
    (Color(0xFF1D4ED8), Color(0xFFE5EDFD)),
    (Color(0xFFB45309), Color(0xFFFEF3E2)),
    (Color(0xFF9D174D), Color(0xFFFCE7F1)),
    (Color(0xFF0F766E), Color(0xFFDDF4F1)),
    (Color(0xFF6D28D9), Color(0xFFEEE7FD)),
    (AppColors.primary, AppColors.accent),
  ];

  final String name;
  final double size;

  /// A border around the circle, for the reader's own place.
  final Color? ring;

  /// As the API sends it. Null shows the first letter.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final (ink, tint) = _palette[trimmed.codeUnits.fold(0, (sum, unit) => sum + unit) % _palette.length];
    final photo = Get.find<AppConfig>().mediaUrl(imageUrl);
    final initial = Center(
      child: Text(
        trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: GoogleFonts.poppins(fontSize: size * 0.4, fontWeight: FontWeight.w600, color: ink),
      ),
    );

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
        foregroundDecoration: ring == null
            ? null
            : BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ring!, width: 2.5),
              ),
        child: photo == null ? initial : Image.network(photo, fit: BoxFit.cover, errorBuilder: (_, _, _) => initial),
      ),
    );
  }
}

/// "This week" or "All time", as one control on the green.
class LeaderboardPeriods extends StatelessWidget {
  const LeaderboardPeriods({super.key, required this.isThisWeek, required this.onChanged});

  final bool isThisWeek;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.onPrimary.withValues(alpha: 0.12), borderRadius: AppRadius.fullAll),
      child: Row(
        children: [
          for (final (thisWeek, label) in [(true, 'Minggu ini'.tr), (false, 'Sepanjang waktu'.tr)])
            Expanded(
              child: Semantics(
                button: true,
                selected: isThisWeek == thisWeek,
                child: Material(
                  color: isThisWeek == thisWeek ? AppColors.card : Colors.transparent,
                  borderRadius: AppRadius.fullAll,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(thisWeek),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: isThisWeek == thisWeek ? FontWeight.w600 : FontWeight.w500,
                          color: isThisWeek == thisWeek
                              ? AppColors.foreground
                              : AppColors.onPrimary.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The first three readers on raised blocks, ordered 2, 1, 3.
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({super.key, required this.rows});

  /// One to three rows, best first.
  final List<LeaderboardRow> rows;

  @override
  Widget build(BuildContext context) {
    final places = [(1, 90.0), (0, 120.0), (2, 70.0)];

    return Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, height) in places)
          Expanded(
            child: index < rows.length
                ? _Place(row: rows[index], place: index + 1, height: height)
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({required this.row, required this.place, required this.height});

  final LeaderboardRow row;
  final int place;
  final double height;

  @override
  Widget build(BuildContext context) {
    final name = row.isMe ? '${row.name} (${'kamu'.tr})' : row.name;

    return MergeSemantics(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: EdgeInsets.only(top: place == 1 ? 14 : 0),
                child: LeaderboardAvatar(
                  name: row.name,
                  imageUrl: row.avatarUrl,
                  size: place == 1 ? 54 : 46,
                  ring: row.isMe ? AppColors.onPrimary : null,
                ),
              ),
              if (place == 1)
                const Positioned(top: -6, child: Icon(Iconsax.crown_1, size: 22, color: Color(0xFFF2C14E))),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.onPrimary),
          ),
          Text(
            '@count selesai'.trParams({'count': '${row.count}'}),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.onPrimary.withValues(alpha: 0.75)),
          ),
          const SizedBox(height: 6),
          Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.onPrimary.withValues(alpha: place == 1 ? 0.2 : 0.12),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Text(
              '$place',
              textScaler: TextScaler.noScaling,
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// A reader from the fourth place on.
class LeaderboardRowTile extends StatelessWidget {
  const LeaderboardRowTile({super.key, required this.row, this.isFirst = false});

  final LeaderboardRow row;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Container(
        decoration: BoxDecoration(
          color: row.isMe ? AppColors.accent : null,
          border: isFirst ? null : const Border(top: BorderSide(color: AppColors.mutedSurface)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          spacing: 12,
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '${row.rank}',
                textScaler: TextScaler.noScaling,
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF9A9DA3)),
              ),
            ),
            LeaderboardAvatar(name: row.name, imageUrl: row.avatarUrl),
            Expanded(
              child: Text(
                row.isMe ? '${row.name} (${'kamu'.tr})' : row.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ),
            Text(
              '@count selesai'.trParams({'count': '${row.count}'}),
              style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}

/// The reader's own place, pinned at the bottom of the page.
class LeaderboardMyPlace extends StatelessWidget {
  const LeaderboardMyPlace({super.key, required this.row});

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onPrimary);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: MergeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Color(0x33000000), offset: Offset(0, 10), blurRadius: 24, spreadRadius: -12),
              ],
            ),
            child: Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${row.rank}',
                    textScaler: TextScaler.noScaling,
                    style: style.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                LeaderboardAvatar(name: row.name, imageUrl: row.avatarUrl),
                Expanded(
                  child: Text('${row.name} (${'kamu'.tr})', maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                ),
                Text(
                  '@count selesai'.trParams({'count': '${row.count}'}),
                  style: style.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: style.color?.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
