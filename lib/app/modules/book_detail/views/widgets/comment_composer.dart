import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:get/get.dart' show Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_scroll_behavior.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_comment.dart';
import '../../../../data/providers/api_exception.dart';
import '../../../../data/repositories/comment_repository.dart';

/// Writes a comment with emoji and photos. What was typed stays when sending
/// fails.
abstract final class CommentComposer {
  static Future<BookComment?> show({
    required String slug,
    required CommentRepository repository,
    required bool needsRules,
  }) => AppSheet.show<BookComment>(
    title: 'Tulis komentar'.tr,
    builder: (_) => _Composer(slug: slug, repository: repository, needsRules: needsRules),
  );
}

class _Composer extends StatefulWidget {
  const _Composer({required this.slug, required this.repository, required this.needsRules});

  final String slug;
  final CommentRepository repository;
  final bool needsRules;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  static const _maxPhotos = 3;
  static const _maxBytes = 5 * 1024 * 1024;
  static const _minLength = 2;
  static const _maxLength = 1000;

  final _picker = ImagePicker();
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _photos = <XFile>[];
  bool _showsEmoji = false;
  bool _isSending = false;
  bool _acceptsRules = false;
  String? _error;

  bool get _needsRules => widget.needsRules && _photos.isNotEmpty;

  bool get _canSend =>
      !_isSending && (_text.text.trim().isNotEmpty || _photos.isNotEmpty) && (!_needsRules || _acceptsRules);

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() => _error = null));
    _focus.addListener(() {
      // The keyboard and the emoji would not fit together.
      if (_focus.hasFocus && _showsEmoji) {
        setState(() => _showsEmoji = false);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final room = _maxPhotos - _photos.length;

    if (room <= 0) {
      AppToast.warning('Maksimal 3 foto'.tr);

      return;
    }

    try {
      // Smaller copies upload faster. The server makes its own anyway.
      final picked = source == ImageSource.camera
          ? [await _picker.pickImage(source: source, maxWidth: 2048, maxHeight: 2048, imageQuality: 85)]
          : room == 1
          ? [await _picker.pickImage(source: source, maxWidth: 2048, maxHeight: 2048, imageQuality: 85)]
          : await _picker.pickMultiImage(maxWidth: 2048, maxHeight: 2048, imageQuality: 85, limit: room);
      final accepted = <XFile>[];

      for (final photo in picked.nonNulls.take(room)) {
        if (await photo.length() <= _maxBytes) {
          accepted.add(photo);
        } else {
          AppToast.warning('Ukuran foto maksimal 5 MB'.tr);
        }
      }

      if (mounted) {
        setState(() => _photos.addAll(accepted));
      }
    } on PlatformException catch (error) {
      // The reader said no to the camera or the gallery.
      debugPrint('No photo was picked: ${error.code}');
      AppToast.warning(
        source == ImageSource.camera ? 'Kamera tidak bisa dibuka'.tr : 'Galeri tidak bisa dibuka'.tr,
        message: 'Izinkan aksesnya di pengaturan HP.'.tr,
      );
    }
  }

  void _toggleEmoji() {
    if (_showsEmoji) {
      _focus.requestFocus();
    } else {
      _focus.unfocus();
    }

    setState(() => _showsEmoji = !_showsEmoji);
  }

  /// At the cursor, replacing whatever is selected.
  void _insert(String emoji) {
    final value = _text.value;
    final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: value.text.length);
    final next = value.text.replaceRange(selection.start, selection.end, emoji);

    if (next.length <= _maxLength) {
      _text.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: selection.start + emoji.length),
      );
    }
  }

  Future<void> _send() async {
    final body = _text.text.trim();

    if (body.isNotEmpty && body.length < _minLength) {
      setState(() => _error = 'Komentar terlalu pendek'.tr);

      return;
    }

    setState(() => _isSending = true);

    try {
      final comment = await widget.repository.add(
        widget.slug,
        body: body,
        photoPaths: [for (final photo in _photos) photo.path],
        acceptsRules: _needsRules && _acceptsRules,
      );

      if (mounted) {
        Navigator.of(context).pop(comment);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _error = error.fieldErrors.values.firstOrNull ?? error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return PopScope(
      canPop: !_isSending,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _text,
            focusNode: _focus,
            hint: 'Apa pendapatmu tentang buku ini?'.tr,
            errorText: _error,
            isFilled: true,
            isEnabled: !_isSending,
            maxLines: 4,
            maxLength: _maxLength,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 12),
          if (_photos.isNotEmpty) ...[
            // Three 92 dp tiles are wider than a 320 dp phone; they shrink a little there.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 14,
                children: [
                  for (final photo in _photos)
                    _Thumb(photo: photo, onRemove: _isSending ? null : () => setState(() => _photos.remove(photo))),
                  if (_photos.length < _maxPhotos) _AddPhoto(onTap: () => _pick(ImageSource.gallery)),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text('@count dari 3 foto, maksimal 5 MB'.trParams({'count': '${_photos.length}'}), style: muted),
              ),
              Text('${_text.text.characters.length} / $_maxLength', style: muted),
            ],
          ),
          if (_needsRules) ...[
            const SizedBox(height: 12),
            AppCheckbox(
              value: _acceptsRules,
              label:
                  'Foto ini milikku, sopan, dan tidak menampilkan orang lain tanpa izin. Foto pertama diperiksa admin.'
                      .tr,
              onChanged: (value) => setState(() => _acceptsRules = value),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              AppRoundButton(
                tooltip: 'Galeri'.tr,
                background: AppColors.muted,
                onTap: () => _pick(ImageSource.gallery),
                child: const Icon(Iconsax.gallery, size: 20, color: AppColors.foreground),
              ),
              AppRoundButton(
                tooltip: 'Kamera'.tr,
                background: AppColors.muted,
                onTap: () => _pick(ImageSource.camera),
                child: const Icon(Iconsax.camera, size: 20, color: AppColors.foreground),
              ),
              AppRoundButton(
                tooltip: 'Emoji'.tr,
                background: _showsEmoji ? AppColors.accent : AppColors.muted,
                onTap: _toggleEmoji,
                child: Icon(
                  Iconsax.emoji_happy,
                  size: 20,
                  color: _showsEmoji ? AppColors.onAccent : AppColors.foreground,
                ),
              ),
              const Spacer(),
              AppButton(
                label: 'Kirim'.tr,
                icon: Iconsax.send_1,
                isLoading: _isSending,
                onPressed: _canSend || _isSending ? _send : null,
              ),
            ],
          ),
          if (_showsEmoji) ...[const SizedBox(height: 12), _EmojiPanel(onPick: _insert)],
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.photo, required this.onRemove});

  final XFile photo;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: Image.file(
              File(photo.path),
              width: 92,
              height: 92,
              fit: BoxFit.cover,
              cacheWidth: 280,
              semanticLabel: 'Foto komentar'.tr,
            ),
          ),
          Positioned(
            top: -8,
            right: -8,
            child: IconButton(
              onPressed: onRemove,
              tooltip: 'Hapus foto'.tr,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              padding: EdgeInsets.zero,
              icon: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.foreground,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 2),
                ),
                child: const Icon(Icons.close_rounded, size: 14, color: AppColors.card),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhoto extends StatelessWidget {
  const _AddPhoto({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tambah foto'.tr,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 92,
            child: Icon(Iconsax.add, size: 26, color: AppColors.mutedForeground),
          ),
        ),
      ),
    );
  }
}

/// A short list that fits books. Every other emoji is on the keyboard.
class _EmojiPanel extends StatelessWidget {
  const _EmojiPanel({required this.onPick});

  final ValueChanged<String> onPick;

  static const _emoji = [
    '😀', '😍', '🥹', '😂', '😮', '😢', '🔥', '❤️', '👏', '🙏', '✨', '💡', '📚', '📖', '🎧', '☕', //
    '🌧️', '🌿', '💪', '🎯', '🤔', '😴', '🥰', '😅', '🙌', '👍', '💯', '⭐', '🌙', '🎉', '📝', '🧠', //
    '😊', '😎', '🤩', '😭', '😱', '🤗', '💔', '💖', '👀', '👌', '🤝', '🌟', '🚀', '🌈', '☀️', '🍃', //
    '🏆', '🎓', '💼', '💰', '⏰', '📌', '🔖', '✅', '❓', '❗', '🕯️', '🌸', //
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: AppScrollOnlyIfNeeded(
        child: GridView.builder(
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8, mainAxisExtent: 46),
          itemCount: _emoji.length,
          itemBuilder: (context, index) => InkWell(
            onTap: () => onPick(_emoji[index]),
            borderRadius: AppRadius.mdAll,
            child: Center(
              child: Text(_emoji[index], textScaler: TextScaler.noScaling, style: GoogleFonts.poppins(fontSize: 25)),
            ),
          ),
        ),
      ),
    );
  }
}
