enum HtmlBlockType { paragraph, heading, quote, bullet, numbered, divider }

class HtmlRun {
  const HtmlRun(this.text, {this.isBold = false, this.isItalic = false});

  final String text;
  final bool isBold;
  final bool isItalic;
}

class HtmlBlock {
  const HtmlBlock(this.type, this.runs, {this.number = 0});

  final HtmlBlockType type;
  final List<HtmlRun> runs;

  /// Of a numbered item.
  final int number;
}

/// Reads the small set of HTML the admin editor can make. Unknown tags keep
/// their text, so nothing a writer wrote is lost.
abstract final class SimpleHtml {
  static final _token = RegExp(r'<(/?)([a-zA-Z0-9]+)[^>]*>|([^<]+)|<');
  static final _entity = RegExp(r'&(#x?[0-9a-fA-F]+|[a-zA-Z]+);');

  static const _named = {
    'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'", 'nbsp': ' ', 'hellip': '…', 'ndash': '–', //
    'mdash': '—', 'lsquo': '‘', 'rsquo': '’', 'ldquo': '“', 'rdquo': '”', 'bull': '•',
  };

  static List<HtmlBlock> parse(String html) {
    final blocks = <HtmlBlock>[];
    final lists = <({bool isNumbered, int count})>[];
    var runs = <HtmlRun>[];
    var type = HtmlBlockType.paragraph;
    var number = 0;
    var bold = 0;
    var italic = 0;
    var quotes = 0;

    void flush() {
      final trimmed = _trim(runs);

      if (trimmed.isNotEmpty) {
        blocks.add(HtmlBlock(type, trimmed, number: number));
      }

      runs = [];
      type = quotes > 0 ? HtmlBlockType.quote : HtmlBlockType.paragraph;
    }

    for (final match in _token.allMatches(html)) {
      final text = match.group(3) ?? (match.group(2) == null ? '<' : null);

      if (text != null) {
        final value = decode(text).replaceAll(RegExp(r'[ \t\r\n]+'), ' ');
        runs.add(HtmlRun(value, isBold: bold > 0, isItalic: italic > 0));
        continue;
      }

      final isEnd = match.group(1) == '/';
      final change = isEnd ? -1 : 1;

      switch (match.group(2)!.toLowerCase()) {
        case 'b' || 'strong':
          bold = (bold + change).clamp(0, 99);
        case 'i' || 'em':
          italic = (italic + change).clamp(0, 99);
        case 'br':
          runs.add(const HtmlRun('\n'));
        case 'hr':
          flush();
          blocks.add(const HtmlBlock(HtmlBlockType.divider, []));
        case 'h1' || 'h2' || 'h3' || 'h4':
          flush();
          if (!isEnd) {
            type = HtmlBlockType.heading;
          }
        case 'blockquote':
          flush();
          quotes = (quotes + change).clamp(0, 99);
          type = quotes > 0 ? HtmlBlockType.quote : HtmlBlockType.paragraph;
        case 'ul' || 'ol':
          flush();
          if (!isEnd) {
            lists.add((isNumbered: match.group(2)!.toLowerCase() == 'ol', count: 0));
          } else if (lists.isNotEmpty) {
            lists.removeLast();
          }
        case 'li':
          flush();
          if (!isEnd && lists.isNotEmpty) {
            final list = lists.removeLast();
            lists.add((isNumbered: list.isNumbered, count: list.count + 1));
            number = list.count + 1;
            type = list.isNumbered ? HtmlBlockType.numbered : HtmlBlockType.bullet;
          }
        case 'p' || 'div' || 'pre':
          // Editors wrap the text of list items in paragraphs.
          if (type != HtmlBlockType.bullet && type != HtmlBlockType.numbered) {
            flush();
          }
      }
    }

    flush();

    return blocks;
  }

  /// All text in one line.
  static String toText(String html) =>
      parse(html).map((block) => block.runs.map((run) => run.text).join()).join(' ').trim();

  static String decode(String text) => text.replaceAllMapped(_entity, (match) {
    final name = match.group(1)!;

    if (name.startsWith('#')) {
      final isHex = name.length > 1 && (name[1] == 'x' || name[1] == 'X');
      final code = int.tryParse(name.substring(isHex ? 2 : 1), radix: isHex ? 16 : 10);

      return code == null || code <= 0 || code > 0x10FFFF ? match.group(0)! : String.fromCharCode(code);
    }

    return _named[name] ?? match.group(0)!;
  });

  static List<HtmlRun> _trim(List<HtmlRun> runs) {
    final result = [...runs];

    while (result.isNotEmpty && result.first.text.trim().isEmpty) {
      result.removeAt(0);
    }
    while (result.isNotEmpty && result.last.text.trim().isEmpty) {
      result.removeLast();
    }

    if (result.isNotEmpty) {
      final first = result.first;
      result[0] = HtmlRun(first.text.trimLeft(), isBold: first.isBold, isItalic: first.isItalic);
      final last = result.last;
      result[result.length - 1] = HtmlRun(last.text.trimRight(), isBold: last.isBold, isItalic: last.isItalic);
    }

    return result;
  }
}
