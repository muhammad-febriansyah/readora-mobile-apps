import '../../core/utils/simple_html.dart';

/// One part of a Deep Dive, cut at the headings the editor wrote.
class DeepDiveSection {
  const DeepDiveSection({required this.title, required this.blocks});

  final String title;
  final List<HtmlBlock> blocks;

  int get wordCount => blocks.fold(
    0,
    (sum, block) =>
        sum + block.runs.map((run) => run.text).join().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length,
  );
}

/// A book's Deep Dive (`GET /books/{slug}/deep-dive`).
class DeepDive {
  const DeepDive({required this.sections});

  static DeepDive? tryParse(Object? json, {required String untitled}) {
    // Written in Markdown; the server turns it into safe HTML.
    final content = json is Map ? json['content_html'] : null;

    return content is String && content.trim().isNotEmpty
        ? DeepDive(sections: split(SimpleHtml.parse(content), untitled: untitled))
        : null;
  }

  final List<DeepDiveSection> sections;

  /// About 200 words a minute, at least one.
  int get minutes {
    final words = sections.fold(0, (sum, section) => sum + section.wordCount);

    return words < 200 ? 1 : (words / 200).round();
  }

  /// Each heading starts a section. Text before the first heading gets [untitled].
  static List<DeepDiveSection> split(List<HtmlBlock> blocks, {required String untitled}) {
    final sections = <DeepDiveSection>[];
    var title = untitled;
    var current = <HtmlBlock>[];

    void close() {
      if (current.isNotEmpty) {
        sections.add(DeepDiveSection(title: title, blocks: current));
      }
    }

    for (final block in blocks) {
      if (block.type == HtmlBlockType.heading) {
        close();
        title = block.runs.map((run) => run.text).join().trim();
        current = [];
      } else {
        current.add(block);
      }
    }

    close();

    return sections;
  }
}

/// Why the Deep Dive is not shown.
enum DeepDiveLock { tokens, notEnoughTokens, members, missing }
