import 'package:get/get.dart';

import '../../data/models/home_data.dart';
import '../../routes/app_pages.dart';

/// Route argument of a room: which book, or which chat without one.
class LibbiRoomOpening {
  const LibbiRoomOpening({this.book, this.conversationId, this.chapterId, this.draft});

  /// Null for a chat that is not about one book.
  final BookItem? book;

  /// Only for a chat without a book that was started before.
  final int? conversationId;

  /// The chapter to talk about first.
  final int? chapterId;

  /// Waits in the field, ready to be changed and sent.
  final String? draft;

  Future<void> open() async => Get.toNamed<void>(Routes.ASSISTANT_CHAT, arguments: this, preventDuplicates: false);
}
