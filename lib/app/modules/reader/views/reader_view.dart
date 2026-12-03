import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/readable_summary.dart';
import '../controllers/reader_controller.dart';
import 'widgets/reader_bottom_bar.dart';
import 'widgets/reader_chapter.dart';
import 'widgets/reader_finish.dart';
import 'widgets/reader_header.dart';
import 'widgets/reader_highlight_panel.dart';

/// Text in a card over the green header. The label and the chapters fold away
/// while the reader scrolls down.
class ReaderView extends StatefulWidget {
  const ReaderView({super.key});

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  late final ReaderController _controller;
  final _isFolded = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    // The parameters belong to the newest route later on.
    _controller = Get.find<ReaderController>(
      tag: ReaderController.tagOf(Get.parameters['slug'] ?? '', int.tryParse(Get.parameters['summaryId'] ?? '') ?? 0),
    );
  }

  @override
  void dispose() {
    _isFolded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final summary = _controller.summary.value;
      final error = _controller.loadError.value;
      final paper = _controller.settings.paper.value;

      if (summary != null && _controller.isFinished.value) {
        return ReaderFinish(controller: _controller, summary: summary);
      }

      final hasPanel = _controller.highlights.hasPanel;

      return AnnotatedRegion(
        value: _controller.settings.navigationBar,
        child: PopScope(
          // Back closes the panel or the marker tool first.
          canPop: !hasPanel,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _controller.highlights.reset();
            }
          },
          child: Scaffold(
            backgroundColor: paper.page,
            body: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _controller.touch(),
              child: Stack(
                children: [
                  const Positioned(top: 0, left: 0, right: 0, height: 400, child: AppGreenBackdrop()),
                  Column(
                    children: [
                      SizedBox(height: MediaQuery.paddingOf(context).top),
                      ReaderTopBar(controller: _controller),
                      Expanded(
                        child: switch ((summary, error)) {
                          (final summary?, _) => _page(summary),
                          (_, final error?) => _Card(
                            child: Center(
                              child: SingleChildScrollView(
                                child: AppEmptyState(
                                  icon: Iconsax.book_1,
                                  title: 'Ringkasan belum bisa dimuat'.tr,
                                  description: error,
                                  action: AppButton(
                                    label: 'Coba lagi'.tr,
                                    icon: Iconsax.refresh,
                                    onPressed: _controller.load,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _ => const _Card(child: ReaderSkeleton()),
                        },
                      ),
                    ],
                  ),
                  if (summary != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ReaderHighlightPanel(controller: _controller, summary: summary),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _page(ReadableSummary summary) {
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: _isFolded,
          builder: (context, isFolded, child) => AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            child: isFolded ? const SizedBox(width: double.infinity, height: 6) : child,
          ),
          child: Column(
            children: [
              ReaderLabel(controller: _controller, summary: summary),
              ReaderChapterChips(controller: _controller, summary: summary),
            ],
          ),
        ),
        Expanded(
          child: Obx(
            () => _Card(
              color: _controller.settings.paper.value.background,
              child: ReaderChapterText(
                key: ValueKey(summary.chapters[_controller.chapterIndex.value].id),
                controller: _controller,
                summary: summary,
                index: _controller.chapterIndex.value,
                onFold: (isFolded) => _isFolded.value = isFolded,
              ),
            ),
          ),
        ),
        ReaderBottomBar(controller: _controller, summary: summary),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.color = AppColors.card});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.hero)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox.expand(child: child),
      ),
    );
  }
}
