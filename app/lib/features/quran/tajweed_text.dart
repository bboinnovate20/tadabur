import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'reading_settings.dart' show ReaderTheme;
import 'tajweed.dart';

/// An ayah's text with its tajweed rules coloured, then its end sign. A tap
/// on a coloured letter reports the rule(s) on it. With no spans it is plain
/// text: the same characters either way, only colours change.
class TajweedText extends StatefulWidget {
  const TajweedText({
    super.key,
    required this.text,
    required this.end,
    required this.spans,
    required this.style,
    required this.endColour,
    required this.theme,
    this.endFamily,
    this.maxLines,
    this.onTapRules,
  });

  /// The ayah's text; [spans] are offsets into it.
  final String text;
  final String end;
  final List<TajweedSpan> spans;
  final TextStyle style;
  final Color endColour;

  /// The font for [end] when the text's font can't draw it.
  final String? endFamily;

  /// The reader theme the rules are coloured for.
  final ReaderTheme theme;
  final int? maxLines;
  final ValueChanged<List<TajweedRule>>? onTapRules;

  @override
  State<TajweedText> createState() => _TajweedTextState();
}

class _TajweedTextState extends State<TajweedText> {
  final _key = GlobalKey();
  late List<TajweedRun> _runs;

  @override
  void initState() {
    super.initState();
    _runs = tajweedRuns(widget.text, widget.spans);
  }

  @override
  void didUpdateWidget(TajweedText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text || !identical(old.spans, widget.spans)) {
      _runs = tajweedRuns(widget.text, widget.spans);
    }
  }

  List<TajweedRule> _rulesAt(int offset) {
    var at = 0;
    for (final r in _runs) {
      if (offset >= at && offset < at + r.text.length) return r.rules;
      at += r.text.length;
    }
    return const [];
  }

  void _tap(TapUpDetails d) {
    final box = _key.currentContext?.findRenderObject();
    if (box is! RenderParagraph) return;
    final pos = box.getPositionForOffset(box.globalToLocal(d.globalPosition));
    // The letter under the finger: the caret lands on one of its edges.
    final rules = {
      ..._rulesAt(pos.offset),
      if (pos.offset > 0) ..._rulesAt(pos.offset - 1),
    }.toList();
    if (rules.isNotEmpty) widget.onTapRules!(rules);
  }

  @override
  Widget build(BuildContext context) {
    final text = Text.rich(
      key: _key,
      TextSpan(
        children: [
          for (final r in _runs)
            TextSpan(
              text: r.text,
              style: r.rules.isEmpty
                  ? null
                  : TextStyle(color: r.rules.first.colour(widget.theme)),
            ),
          TextSpan(
            text: widget.end,
            style: TextStyle(
              color: widget.endColour,
              fontFamily: widget.endFamily,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
      style: widget.style,
    );
    if (widget.onTapRules == null || widget.spans.isEmpty) return text;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: _tap,
      child: text,
    );
  }
}
