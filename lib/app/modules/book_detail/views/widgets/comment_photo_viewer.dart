import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' show Get, GetNavigation, Inst, Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_comment.dart';
import '../../controllers/book_detail_controller.dart';
import 'comment_media.dart';

/// Photos over the whole screen. Pinch to look closer.
class CommentPhotoViewer extends StatefulWidget {
  const CommentPhotoViewer({super.key, required this.controller, required this.comment, required this.initialIndex});

  final BookDetailController controller;
  final BookComment comment;
  final int initialIndex;

  static Future<void> open(BookDetailController controller, BookComment comment, int index) =>
      Navigator.of(Get.context!).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => CommentPhotoViewer(controller: controller, comment: comment, initialIndex: index),
        ),
      );

  @override
  State<CommentPhotoViewer> createState() => _CommentPhotoViewerState();
}

class _CommentPhotoViewerState extends State<CommentPhotoViewer> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  /// Swiping sideways moves the photo while it is enlarged.
  bool _isZoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;
    final createdAt = comment.createdAt;
    final soft = Colors.white.withValues(alpha: 0.7);
    final button = Colors.white.withValues(alpha: 0.12);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0B0C),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    AppRoundButton(
                      tooltip: 'Tutup'.tr,
                      background: button,
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Iconsax.close_circle, size: 20, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        '@current dari @total'.trParams({
                          'current': '${_index + 1}',
                          'total': '${comment.photos.length}',
                        }),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white),
                      ),
                    ),
                    if (comment.isMine)
                      const SizedBox(width: 44)
                    else
                      AppRoundButton(
                        tooltip: 'Laporkan komentar'.tr,
                        background: button,
                        onTap: () => CommentReportSheet.show(widget.controller, comment),
                        child: const Icon(Iconsax.flag, size: 20, color: Colors.white),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  physics: _isZoomed ? const NeverScrollableScrollPhysics() : null,
                  itemCount: comment.photos.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => _ZoomablePhoto(
                    photo: comment.photos[index],
                    onZoom: (isZoomed) {
                      if (isZoomed != _isZoomed) {
                        setState(() => _isZoomed = isZoomed);
                      }
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        AppAvatar(
                          name: comment.authorName,
                          imageUrl: Get.find<AppConfig>().mediaUrl(comment.authorAvatarUrl),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                comment.authorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              if (createdAt != null)
                                Text(TimeAgo.of(createdAt), style: GoogleFonts.poppins(fontSize: 12, color: soft)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (comment.body.isNotEmpty)
                      Text(
                        comment.body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    Obx(() {
                      final latest = widget.controller.latest(comment);

                      return Row(
                        spacing: 8,
                        children: [
                          for (final type in ReactionType.values)
                            Semantics(
                              button: true,
                              selected: latest.hasMine(type),
                              child: Material(
                                color: Colors.white.withValues(alpha: latest.hasMine(type) ? 0.28 : 0.1),
                                shape: const CircleBorder(),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => widget.controller.react(latest, type),
                                  child: SizedBox.square(
                                    dimension: 46,
                                    child: Center(
                                      child: Text(
                                        type.emoji,
                                        textScaler: TextScaler.noScaling,
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({required this.photo, required this.onZoom});

  final CommentPhoto photo;
  final ValueChanged<bool> onZoom;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _transform = TransformationController();

  @override
  void initState() {
    super.initState();
    _transform.addListener(() => widget.onZoom(_transform.value.getMaxScaleOnAxis() > 1.02));
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _transform,
      maxScale: 4,
      child: Center(
        child: Image.network(
          Get.find<AppConfig>().mediaUrl(widget.photo.url) ?? widget.photo.url,
          fit: BoxFit.contain,
          semanticLabel: 'Foto komentar'.tr,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white)),
          errorBuilder: (_, _, _) => const Icon(Iconsax.gallery_slash, size: 40, color: Colors.white54),
        ),
      ),
    );
  }
}
