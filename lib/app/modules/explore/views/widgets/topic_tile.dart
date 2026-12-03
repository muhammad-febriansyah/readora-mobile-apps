import 'package:get/get.dart' show Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/category_icon.dart';
import '../../../../data/models/explore_data.dart';

/// Two topics next to each other, more on wide screens.
class TopicGrid extends StatelessWidget {
  const TopicGrid({super.key, required this.topics, required this.onTap});

  static const _gap = 10.0;

  final List<Topic> topics;
  final ValueChanged<Topic> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 200).floor().clamp(2, 4);
        final width = ((constraints.maxWidth - _gap * (columns - 1)) / columns).floorToDouble();

        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final (index, topic) in topics.indexed)
              SizedBox(
                width: width,
                child: TopicTile(topic: topic, color: CategoryIcon.colorAt(index), onTap: () => onTap(topic)),
              ),
          ],
        );
      },
    );
  }
}

class TopicTile extends StatelessWidget {
  const TopicTile({super.key, required this.topic, required this.color, required this.onTap});

  final Topic topic;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Dark enough to read on the tint of the same color.
    final ink = Color.lerp(color, AppColors.foreground, 0.35)!;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: Color.lerp(color, AppColors.card, 0.89),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned(
                  right: -8,
                  bottom: -10,
                  child: Icon(CategoryIcon.of(topic.name), size: 58, color: color.withValues(alpha: 0.16)),
                ),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 86),
                  padding: const EdgeInsets.fromLTRB(14, 13, 22, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 14, height: 1.25, fontWeight: FontWeight.w600, color: ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@count buku'.trParams({'count': '${topic.booksCount}'}),
                        style: GoogleFonts.poppins(fontSize: 11.5, color: ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
