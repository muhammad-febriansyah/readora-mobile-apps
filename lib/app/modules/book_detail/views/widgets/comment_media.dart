import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_comment.dart';
import '../../controllers/book_detail_controller.dart';

/// Up to three photos next to each other. One photo keeps its shape.
class CommentPhotos extends StatelessWidget {
  const CommentPhotos({super.key, required this.photos, required this.onOpen});

  final List<CommentPhoto> photos;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final isPending = photos.any((photo) => photo.isPending);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Row(
          spacing: 8,
          children: [
            for (final (index, photo) in photos.indexed)
              Expanded(
                child: AspectRatio(
                  aspectRatio: photos.length == 1 ? (photo.width / photo.height).clamp(0.9, 1.8) : 1.1,
                  child: CommentPhotoImage(
                    photo: photo,
                    label: 'Foto @number'.trParams({'number': '${index + 1}'}),
                    onTap: () => onOpen(index),
                  ),
                ),
              ),
          ],
        ),
        if (isPending)
          Text(
            'Menunggu persetujuan admin, baru kamu yang melihatnya.'.tr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onWarning),
          ),
      ],
    );
  }
}

class CommentPhotoImage extends StatelessWidget {
  const CommentPhotoImage({super.key, required this.photo, required this.label, required this.onTap});

  final CommentPhoto photo;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      image: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: LayoutBuilder(
            builder: (context, constraints) => Image.network(
              Get.find<AppConfig>().mediaUrl(photo.url) ?? photo.url,
              fit: BoxFit.cover,
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              cacheWidth: (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context)).round(),
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: AppColors.muted,
                child: Center(child: Icon(Iconsax.gallery_slash, color: AppColors.mutedForeground)),
              ),
              frameBuilder: (_, child, frame, wasLoaded) =>
                  wasLoaded || frame != null ? child : const ColoredBox(color: AppColors.muted),
            ),
          ),
        ),
      ),
    );
  }
}

/// The reactions of a comment and a button for another one.
class CommentReactions extends StatelessWidget {
  const CommentReactions({super.key, required this.comment, required this.onReact});

  final BookComment comment;
  final ValueChanged<ReactionType> onReact;

  Future<void> _choose() async {
    final type = await AppSheet.show<ReactionType>(
      title: 'Beri reaksi'.tr,
      builder: (context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final type in ReactionType.values)
            _Choice(type: type, isSelected: comment.hasMine(type), onTap: () => Navigator.of(context).pop(type)),
        ],
      ),
    );

    if (type != null) {
      onReact(type);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final reaction in comment.reactions)
          _Pill(
            label: '${reaction.type.emoji} ${reaction.count}',
            isSelected: reaction.isMine,
            onTap: () => onReact(reaction.type),
          ),
        Tooltip(
          message: 'Beri reaksi'.tr,
          child: Material(
            color: AppColors.muted,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _choose,
              child: const SizedBox.square(
                dimension: 34,
                child: Icon(Iconsax.emoji_happy, size: 18, color: AppColors.mutedForeground),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.accent : AppColors.muted,
        shape: StadiumBorder(
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 34),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppColors.onAccent : AppColors.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.type, required this.isSelected, required this.onTap});

  final ReactionType type;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.accent : AppColors.muted,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 50,
            child: Center(
              child: Text(type.emoji, textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 25)),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class CommentReportSheet {
  /// Sent to the admin as they are.
  static const _reasons = ['Spam atau promosi', 'Kasar atau menyinggung', 'Membocorkan isi buku', 'Alasan lain'];

  static Future<void> show(BookDetailController controller, BookComment comment) async {
    final reason = await AppSheet.show<String>(
      title: 'Kenapa melaporkan komentar ini?'.tr,
      builder: (context) => Column(
        children: [
          for (final reason in _reasons)
            AppMenuTile(icon: Iconsax.flag, label: reason.tr, onTap: () => Navigator.of(context).pop(reason)),
        ],
      ),
    );

    if (reason != null) {
      await controller.reportComment(comment, reason);
    }
  }
}
