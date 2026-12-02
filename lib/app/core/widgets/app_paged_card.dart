import 'package:get/get.dart' show Obx, Trans;
import 'package:material_ui/material_ui.dart';

import '../utils/paged_controller.dart';
import 'app_feedback.dart';
import 'app_green_page.dart';

/// The card of a page that is one growing list, in each of its states.
class AppPagedCard<T> extends StatelessWidget {
  const AppPagedCard({super.key, required this.controller, required this.empty, required this.itemBuilder});

  final PagedController<T> controller;
  final Widget empty;
  final Widget Function(T item, bool isLast) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return AppPageCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      minHeight: 280,
      child: Obx(() {
        final list = controller.list.value;
        final error = controller.error.value;

        if (list == null) {
          return error == null
              ? Semantics(
                  label: 'Memuat'.tr,
                  child: Column(
                    children: [
                      for (var row = 0; row < 5; row++)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          child: Row(
                            spacing: 14,
                            children: [
                              AppSkeleton(width: 42, height: 42, radius: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 8,
                                  children: [AppSkeleton(width: 160), AppSkeleton(width: 110, height: 12)],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                )
              : AppLoadError(message: error, onRetry: controller.load);
        }

        if (list.items.isEmpty) {
          return empty;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, item) in list.items.indexed) itemBuilder(item, index == list.items.length - 1),
            if (controller.isLoadingMore.value) const AppLoadingMore(),
          ],
        );
      }),
    );
  }
}
