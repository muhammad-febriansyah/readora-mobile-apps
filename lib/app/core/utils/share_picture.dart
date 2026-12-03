import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderBox, RenderRepaintBoundary;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' show Trans;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'app_toast.dart';

/// Turns a widget into a picture on the phone and opens the share menu.
abstract final class SharePicture {
  static const _width = 1080;

  /// [card] is the key of a [RepaintBoundary]. iPads show the menu next to [button].
  static Future<void> share(GlobalKey card, {required String fileName, GlobalKey? button}) async {
    try {
      final boundary = card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      // The same size on every phone.
      final image = await boundary.toImage(pixelRatio: _width / boundary.size.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (bytes == null) {
        throw StateError('The picture is empty.');
      }

      final folder = await getTemporaryDirectory();
      final file = File('${folder.path}/$fileName.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      final box = button?.currentContext?.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (error) {
      debugPrint('The picture was not shared: $error');
      AppToast.error('Gambar gagal dibagikan'.tr);
    }
  }
}
