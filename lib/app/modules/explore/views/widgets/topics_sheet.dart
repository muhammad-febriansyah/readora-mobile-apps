import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/explore_data.dart';
import 'topic_tile.dart';

/// Every topic. Returns the chosen one.
abstract final class TopicsSheet {
  static Future<Topic?> show(List<Topic> topics) => AppSheet.showTall<Topic>(
    title: 'Semua topik'.tr,
    builder: (context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
      child: TopicGrid(topics: topics, onTap: Navigator.of(context).pop),
    ),
  );
}
