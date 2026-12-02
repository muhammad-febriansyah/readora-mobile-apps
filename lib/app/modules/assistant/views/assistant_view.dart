import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/libbi.dart';
import '../../assistant_chat/views/widgets/room_message.dart';
import '../controllers/assistant_controller.dart';
import 'widgets/pick_book_sheet.dart';

/// Libbi: one room for each book.
class AssistantView extends GetView<AssistantController> {
  const AssistantView({super.key});

  static const _shownRooms = 6;

  Future<void> _pickBook() async {
    final book = await PickBookSheet.show();

    if (book != null) {
      await controller.openBook(book);
    }
  }

  Future<void> _showAllRooms() async {
    final room = await AppSheet.showTall<LibbiRoomItem>(
      title: 'Semua ruang'.tr,
      builder: (context) => ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
        children: [
          for (final room in controller.rooms) _RoomTile(room: room, onTap: () => Navigator.of(context).pop(room)),
        ],
      ),
    );

    if (room != null) {
      await controller.openRoom(room);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.status.value;
      final error = controller.error.value;
      final isMember = controller.isMember;

      return AppGreenPage(
        greenHeight: 300,
        onRefresh: controller.reload,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageTitle(
              title: 'Libbi',
              action: controller.rooms.length > _shownRooms
                  ? AppRoundButton(
                      tooltip: 'Semua ruang'.tr,
                      onTap: _showAllRooms,
                      child: const Icon(Iconsax.clock, size: 20, color: AppColors.onPrimary),
                    )
                  : null,
            ),
            _Greeting(status: status, isMember: isMember),
          ],
        ),
        children: [
          if (status == null)
            error == null
                ? const _Skeleton()
                : AppPageCard(
                    child: AppLoadError(message: error, onRetry: controller.load),
                  )
          else ...[
            if (!isMember) ...[
              const _Example(),
              _Invitation(onTap: controller.openPlans),
            ] else
              _Books(books: controller.reading, onTap: controller.openBook, onPick: _pickBook),
            if (isMember || controller.rooms.isNotEmpty) _rooms(context, isMember: isMember),
          ],
        ],
      );
    });
  }

  Widget _rooms(BuildContext context, {required bool isMember}) {
    final rooms = controller.rooms;

    return AppPageCard(
      top: 12,
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: AppSectionTitle(
              title: 'Ruang diskusimu'.tr,
              note: rooms.isEmpty ? null : '@count ruang'.trParams({'count': '${rooms.length}'}),
            ),
          ),
          for (final room in rooms.take(_shownRooms)) _RoomTile(room: room, onTap: () => controller.openRoom(room)),
          if (isMember)
            InkWell(
              onTap: controller.openChat,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  spacing: 14,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Iconsax.messages_2, size: 21, color: Color(0xFF5B21B6)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Obrolan bebas'.tr, style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            'Cari ide bacaan berikutnya'.tr,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.status, required this.isMember});

  final LibbiStatus? status;
  final bool isMember;

  @override
  Widget build(BuildContext context) {
    final status = this.status;

    final note = switch (status) {
      _ when !isMember => 'Tanya, uji, dan terapkan isi buku'.tr,
      LibbiStatus(isAvailable: false) => 'Libbi belum tersedia. Coba lagi nanti.'.tr,
      LibbiStatus(:final usage) when usage.remainingToday > 0 =>
        'Libbi siap berdiskusi, sisa @count pesan hari ini'.trParams({'count': '${usage.remainingToday}'}),
      LibbiStatus(:final usage) when usage.paidMessages > 0 => 'Memakai token, cukup untuk @count pesan.'.trParams({
        'count': '${usage.paidMessages}',
      }),
      LibbiStatus() => 'Pesan hari ini habis, terisi lagi besok.'.tr,
      null => '',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Row(
        spacing: 14,
        children: [
          const AppLibbi(size: 64, background: AppColors.card, color: AppColors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMember ? 'Mau bahas buku apa?'.tr : 'Teman diskusi bukumu'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  note,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The books the reader is in the middle of, or a button to pick any.
class _Books extends StatelessWidget {
  const _Books({required this.books, required this.onTap, required this.onPick});

  final List<BookItem> books;
  final ValueChanged<BookItem> onTap;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    if (books.isEmpty) {
      return AppPageCard(
        child: Column(
          spacing: 12,
          children: [
            Text(
              'Pilih buku yang ingin kamu bahas.'.tr,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
            ),
            AppButton(label: 'Pilih buku'.tr, icon: Iconsax.book_1, isExpanded: true, onPressed: onPick),
          ],
        ),
      );
    }

    return AppPageCard(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      child: Column(
        children: [
          AppSectionTitle(title: 'Sedang kamu baca'.tr, action: 'Pilih buku lain'.tr, onAction: onPick),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final book in books)
                Expanded(
                  child: _BookChoice(book: book, onTap: () => onTap(book)),
                ),
              // One book alone keeps the size it has next to others.
              for (var gap = books.length; gap < 3; gap++) const Spacer(),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookChoice extends StatelessWidget {
  const _BookChoice({required this.book, required this.onTap});

  final BookItem book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Diskusi @title'.trParams({'title': book.title}),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            spacing: 9,
            children: [
              AppCover(title: book.title, url: book.coverUrl, width: constraints.maxWidth),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 34),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppRadius.fullAll),
                child: Text(
                  'Diskusi'.tr,
                  maxLines: 1,
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onAccent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room, required this.onTap});

  final LibbiRoomItem room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final book = room.book;
    final last = room.lastMessage?.replaceAll('**', '').replaceAll('\n', ' ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          spacing: 14,
          children: [
            SizedBox(
              width: 50,
              height: 66,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (book != null)
                    AppCover(title: book.title, url: book.coverUrl, width: 44, radius: 7)
                  else
                    Container(
                      width: 44,
                      height: 66,
                      decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(7)),
                      child: const Icon(Iconsax.messages_2, size: 20, color: Color(0xFF5B21B6)),
                    ),
                  if (book != null)
                    Positioned(
                      right: -2,
                      bottom: -4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: AppColors.card, width: 2),
                        ),
                        child: const AppLibbi(size: 22),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          book?.title ?? room.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall,
                        ),
                      ),
                      if (room.updatedAt case final time?) Text(TimeAgo.of(time), style: muted),
                    ],
                  ),
                  if (last != null)
                    Text(
                      room.isLastFromLibbi ? 'Libbi: $last' : last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a talk looks like, for readers without a membership.
class _Example extends StatelessWidget {
  const _Example();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppPageCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Contoh diskusi'.tr, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 12),
          ReaderBubble(text: 'Aku sering gagal rutin membaca. Mulai dari mana?'.tr),
          LibbiBubble(
            color: AppColors.background,
            text: 'Mulai dari satu halaman di waktu yang sama setiap hari. Setelah terasa ringan, baru tambah.'.tr,
          ),
        ],
      ),
    );
  }
}

class _Invitation extends StatelessWidget {
  const _Invitation({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppPageCard(
      top: 12,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            child: const Icon(Iconsax.lock_1, size: 24, color: AppColors.onAccent),
          ),
          const SizedBox(height: 10),
          Text('Libbi khusus anggota'.tr, textAlign: TextAlign.center, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Buka ruang diskusi untuk setiap buku.'.tr,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 16),
          AppButton(label: 'Lihat paket'.tr, icon: Iconsax.crown_1, isExpanded: true, onPressed: onTap),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat Libbi'.tr,
      child: const AppPageCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            AppSkeleton(width: 150, height: 18),
            Row(
              spacing: 12,
              children: [
                Expanded(child: AppSkeleton(height: 140, radius: 10)),
                Expanded(child: AppSkeleton(height: 140, radius: 10)),
                Expanded(child: AppSkeleton(height: 140, radius: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
