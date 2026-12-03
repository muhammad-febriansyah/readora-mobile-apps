import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show SelectedContentRange;
import 'package:get/get.dart' show Obx, Worker, ever;
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/chapter_text.dart';
import '../../../../data/models/highlight.dart';
import '../../../../data/models/readable_summary.dart';
import '../../controllers/reader_controller.dart';
import '../../controllers/reader_highlights.dart';
import 'reader_chapter.dart';

/// The text of a chapter with its marked passages. Holding the text selects
/// some of it; with the marker tool a tap marks a sentence.
class ReaderMarkedText extends StatefulWidget {
  const ReaderMarkedText({
    super.key,
    required this.controller,
    required this.chapter,
    required this.style,
    required this.boldOf,
    required this.accent,
    required this.isDark,
  });

  final ReaderController controller;
  final SummaryChapter chapter;
  final TextStyle style;
  final TextStyle Function(TextStyle style) boldOf;
  final Color accent;
  final bool isDark;

  @override
  State<ReaderMarkedText> createState() => _ReaderMarkedTextState();
}

class _ReaderMarkedTextState extends State<ReaderMarkedText> {
  final _area = GlobalKey<SelectionAreaState>();
  late final Worker _clearWorker;

  ReaderHighlights get _highlights => widget.controller.highlights;

  @override
  void initState() {
    super.initState();
    _clearWorker = ever(_highlights.clearSelection, (_) => _area.currentState?.selectableRegion.clearSelection());
  }

  @override
  void dispose() {
    _clearWorker.dispose();
    super.dispose();
  }

  void _onChanged(String? text) {
    if (text == null || text.trim().isEmpty) {
      _highlights.show(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = _highlights.textOf(widget.chapter);

    return Obx(() {
      final isMarking = _highlights.isMarking.value;
      final marks = text.isUsable ? _marks(text) : const <_Mark>[];
      final body = _Blocks(
        // The two modes listen to the text in different ways.
        key: ValueKey(isMarking),
        widget: widget,
        text: text,
        marks: marks,
        isMarking: isMarking && text.isUsable,
        selectedId: _highlights.selectedId.value,
      );

      return isMarking
          ? body
          : SelectionArea(
              key: _area,
              // The panel of the reader takes its place.
              contextMenuBuilder: text.isUsable ? null : _defaultMenu,
              onSelectionChanged: (content) => _onChanged(content?.plainText),
              child: body,
            );
    });
  }

  static Widget _defaultMenu(BuildContext context, SelectableRegionState region) =>
      AdaptiveTextSelectionToolbar.selectableRegion(selectableRegionState: region);

  /// Where each passage is now. Those whose words are gone are left out.
  List<_Mark> _marks(ChapterText text) => [
    for (final highlight in _highlights.of(widget.chapter.id))
      if (_highlights.place(widget.chapter, highlight) case final place?)
        (highlight: highlight, start: place.start, end: place.end),
  ];
}

typedef _Mark = ({Highlight highlight, int start, int end});

class _Blocks extends StatefulWidget {
  const _Blocks({
    super.key,
    required this.widget,
    required this.text,
    required this.marks,
    required this.isMarking,
    required this.selectedId,
  });

  final ReaderMarkedText widget;
  final ChapterText text;
  final List<_Mark> marks;
  final bool isMarking;
  final int? selectedId;

  @override
  State<_Blocks> createState() => _BlocksState();
}

class _BlocksState extends State<_Blocks> {
  late final _notifiers = [for (final _ in widget.text.blocks) SelectionListenerNotifier()];
  var _recognizers = <GestureRecognizer>[];
  _StatusListener? _status;

  ReaderHighlights get _highlights => widget.widget.controller.highlights;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _status?.remove();
    final status = SelectableRegionSelectionStatusScope.maybeOf(context);
    _status = status == null ? null : (_StatusListener(status, _onStatus)..add());
  }

  @override
  void dispose() {
    _status?.remove();
    _dispose(_recognizers);

    for (final notifier in _notifiers) {
      notifier.dispose();
    }

    super.dispose();
  }

  static void _dispose(List<GestureRecognizer> recognizers) {
    for (final recognizer in recognizers) {
      recognizer.dispose();
    }
  }

  /// The panel waits until the finger is lifted.
  void _onStatus(SelectableRegionSelectionStatus status) {
    if (status == SelectableRegionSelectionStatus.finalized && !widget.isMarking) {
      // The ranges are known after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _publish();
        }
      });
    }
  }

  void _publish() {
    final ranges = <BlockRange>[];

    for (final (block, notifier) in _notifiers.indexed) {
      final SelectedContentRange? range = notifier.registered ? notifier.selection.range : null;

      if (range != null && range.startOffset != range.endOffset) {
        // A selection that was drawn backwards ends before it starts.
        final isForward = range.startOffset < range.endOffset;
        ranges.add((
          block: block,
          start: isForward ? range.startOffset : range.endOffset,
          end: isForward ? range.endOffset : range.startOffset,
        ));
      }
    }

    final found = widget.text.toServer(ranges);

    if (found != null) {
      _highlights.show((chapterId: widget.widget.chapter.id, start: found.start, end: found.end, quote: found.quote));
    }
  }

  @override
  Widget build(BuildContext context) {
    final old = _recognizers;
    _recognizers = [];
    // The spans on screen use them until this frame is drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) => _dispose(old));

    return HtmlBlocks(
      blocks: widget.text.blocks,
      style: widget.widget.style,
      boldOf: widget.widget.boldOf,
      accent: widget.widget.accent,
      spanOf: _span,
      wrap: widget.isMarking
          ? null
          : (index, text) => SelectionListener(selectionNotifier: _notifiers[index], child: text),
    );
  }

  GestureRecognizer _tap(VoidCallback onTap) {
    final recognizer = TapGestureRecognizer()..onTap = onTap;
    _recognizers.add(recognizer);

    return recognizer;
  }

  TextSpan _span(int index, TextStyle base) {
    final block = widget.text.blocks[index];
    final marks = [
      for (final mark in widget.marks)
        if (widget.text.inBlock(index, start: mark.start, end: mark.end) case final range?)
          (highlight: mark.highlight, start: range.start, end: range.end),
    ]..sort((a, b) => (a.end - a.start).compareTo(b.end - b.start));
    final sentences = widget.isMarking ? widget.text.sentencesOf(index) : const <({int start, int end})>[];

    if (marks.isEmpty && sentences.isEmpty) {
      return HtmlBlocks.spanFor(block, base, widget.widget.boldOf);
    }

    // One recognizer for each passage, however many spans it is drawn with.
    final markTaps = {for (final mark in marks) mark.highlight.id: _tap(() => _highlights.select(mark.highlight))};
    final sentenceTaps = [for (final sentence in sentences) _tap(() => _tapSentence(index, sentence))];
    final cuts = {
      for (final mark in marks) ...[mark.start, mark.end],
      for (final sentence in sentences) ...[sentence.start, sentence.end],
    };
    final children = <TextSpan>[];
    var offset = 0;

    for (final run in block.runs) {
      final end = offset + run.text.length;
      final edges = [offset, ...cuts.where((cut) => cut > offset && cut < end).toList()..sort(), end];
      final style = HtmlBlocks.styleOf(run, base, widget.widget.boldOf);

      for (var part = 0; part < edges.length - 1; part++) {
        final from = edges[part];
        // The shortest passage lies on top.
        final mark = marks.where((mark) => mark.start <= from && from < mark.end).firstOrNull?.highlight;
        final sentence = sentences.indexWhere((sentence) => sentence.start <= from && from < sentence.end);

        children.add(
          TextSpan(
            text: run.text.substring(from - offset, edges[part + 1] - offset),
            style: mark == null
                ? (sentence < 0 ? style : _sentenceStyle(style ?? base))
                : _markStyle(style ?? base, mark),
            recognizer: widget.isMarking && sentence >= 0
                ? sentenceTaps[sentence]
                : mark == null
                ? null
                : markTaps[mark.id],
          ),
        );
      }

      offset = end;
    }

    return TextSpan(style: base, children: children);
  }

  /// Underlined when the reader wrote a note about it.
  TextStyle _markStyle(TextStyle style, Highlight highlight) => style.copyWith(
    backgroundColor: highlight.color.behind(isDark: widget.widget.isDark),
    decoration: highlight.note == null && highlight.id != widget.selectedId ? null : TextDecoration.underline,
    decorationColor: widget.widget.isDark ? highlight.color.fill : highlight.color.ink,
    decorationThickness: highlight.id == widget.selectedId ? 2 : 1.5,
  );

  TextStyle _sentenceStyle(TextStyle style) => style.copyWith(
    decoration: TextDecoration.underline,
    decorationStyle: TextDecorationStyle.dashed,
    decorationColor: style.color?.withValues(alpha: 0.3),
  );

  void _tapSentence(int block, ({int start, int end}) sentence) {
    final found = widget.text.toServer([(block: block, start: sentence.start, end: sentence.end)]);

    if (found != null) {
      _highlights.tapSentence(widget.widget.chapter, (
        chapterId: widget.widget.chapter.id,
        start: found.start,
        end: found.end,
        quote: found.quote,
      ));
    }
  }
}

/// Remembers what it listens to, so it can stop.
class _StatusListener {
  _StatusListener(this._status, this._onChanged);

  final _Status _status;
  final ValueChanged<SelectableRegionSelectionStatus> _onChanged;

  void add() => _status.addListener(_call);

  void remove() => _status.removeListener(_call);

  void _call() => _onChanged(_status.value);
}

typedef _Status = ValueListenable<SelectableRegionSelectionStatus>;
