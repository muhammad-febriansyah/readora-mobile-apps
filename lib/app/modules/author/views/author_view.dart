import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/simple_html.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/explore_data.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../explore/views/widgets/author_avatar.dart';
import '../controllers/author_controller.dart';

class AuthorView extends StatefulWidget {
  const AuthorView({super.key});

  @override
  State<AuthorView> createState() => _AuthorViewState();
}

class _AuthorViewState extends State<AuthorView> {
  static const _shortBio = 220;

  final _tag = UniqueKey().toString();
  late final AuthorController _controller;

  @override
  void initState() {
    super.initState();
    final opening = Get.arguments;
    _controller = Get.put(
      AuthorController(
        slug: Get.parameters['slug'] ?? '',
        books: BookRepository(Get.find()),
        catalog: CatalogRepository(Get.find()),
        opening: opening is AuthorItem ? opening : null,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<AuthorController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      statusBar: SystemUiOverlayStyle.dark,
      greenHeight: 280,
      backdrop: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            // The overscroll above the page keeps the first color.
            stops: [0.5, 1],
            colors: [Color(0xFFE6D3C0), AppColors.background],
          ),
        ),
      ),
      onRefresh: _controller.reload,
      onEnd: _controller.loadMore,
      header: AppPageBar(title: '', color: AppColors.foreground, buttonColor: AppColors.card.withValues(alpha: 0.7)),
      children: [
        Obx(() {
          final author = _controller.author.value;
          final error = _controller.error.value;

          if (error != null) {
            return AppPageCard(
              top: 16,
              child: AppLoadError(message: error, onRetry: _controller.load),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (author != null) _Name(author: author) else const _NameSkeleton(),
              if (author?.bio case final bio?) _bio(context, bio),
              _books(context),
            ],
          );
        }),
      ],
    );
  }

  Widget _bio(BuildContext context, String html) {
    final text = Theme.of(context).textTheme;
    final bio = SimpleHtml.toText(html);
    final isLong = bio.length > _shortBio + 40;
    final isWhole = _controller.showsWholeBio.value || !isLong;

    return AppPageCard(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionTitle(title: 'Tentang penulis'.tr),
          Text(
            isWhole ? bio : '${bio.substring(0, _shortBio).trimRight()}…',
            style: text.bodyMedium?.copyWith(height: 1.65),
          ),
          if (isLong)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _controller.showsWholeBio.toggle,
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(isWhole ? 'Lebih sedikit'.tr : 'Selengkapnya'.tr),
              ),
            ),
        ],
      ),
    );
  }

  Widget _books(BuildContext context) {
    final list = _controller.list.value;

    return AppPageCard(
      top: 12,
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: AppSectionTitle(title: 'Bukunya'.tr),
          ),
          if (list == null)
            for (var row = 0; row < 3; row++) const AppBookTileSkeleton()
          else if (list.items.isEmpty)
            AppEmptyState(icon: Iconsax.book_1, title: 'Belum ada buku'.tr)
          else ...[
            for (final (index, book) in list.items.indexed)
              AppBookTile(
                book: book,
                subtitle: book.categoryName,
                heroTag: _controller.heroTag(book),
                isLast: index == list.items.length - 1,
                onTap: () => _controller.open(book),
                trailing: const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
              ),
            if (_controller.isLoadingMore.value) const AppLoadingMore(),
          ],
        ],
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.author});

  final AuthorItem author;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      child: Column(
        children: [
          // Covers stand on the page itself; a photo gets a white tile.
          AuthorAvatar(
            name: author.name,
            photoUrl: author.photoUrl,
            covers: author.covers,
            size: author.photoUrl == null && author.covers.isNotEmpty ? 150 : 104,
            position: 1,
            background: author.photoUrl == null && author.covers.isNotEmpty ? Colors.transparent : AppColors.card,
          ),
          const SizedBox(height: 12),
          Text(
            author.name,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: AppColors.foreground,
            ),
          ),
          Text(
            '@count buku'.trParams({'count': '${author.booksCount}'}),
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

class _NameSkeleton extends StatelessWidget {
  const _NameSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 18),
      child: Column(
        spacing: 12,
        children: [
          AppSkeleton(width: 104, height: 114, radius: 25),
          AppSkeleton(width: 180, height: 24),
          AppSkeleton(width: 70, height: 14),
        ],
      ),
    );
  }
}
