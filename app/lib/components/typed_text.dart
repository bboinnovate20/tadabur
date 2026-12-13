import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Text that appears letter by letter, each new letter fading in.
/// Restarts when [text] changes. Shows at once with reduced motion.
class TypedText extends StatefulWidget {
  const TypedText({
    super.key,
    required this.text,
    required this.style,
    required this.onTyping,
    this.delay = const Duration(milliseconds: 620),
    this.rate = 38,
  });

  final String text;
  final TextStyle style;

  /// Called with true when typing starts and false when it ends.
  final ValueChanged<bool> onTyping;

  /// Wait before the first letter (e.g. while the screen animates in).
  final Duration delay;

  /// Letters per second.
  final double rate;

  @override
  State<TypedText> createState() => TypedTextState();
}

class TypedTextState extends State<TypedText>
    with SingleTickerProviderStateMixin {
  /// How many letters are still fading in at once.
  static const _tail = 6;
  late final _clock = AnimationController(vsync: this);
  Timer? _start;

  bool get done => _clock.value >= 1;

  @override
  void initState() {
    super.initState();
    _clock.addListener(() => setState(() {}));
    _clock.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onTyping(false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clock.value == 0 && !_clock.isAnimating) _restart(initialDelay: true);
  }

  @override
  void didUpdateWidget(TypedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _restart();
  }

  void _restart({bool initialDelay = false}) {
    _start?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
      widget.onTyping(false);
      return;
    }
    _clock
      ..stop()
      ..value = 0
      ..duration = Duration(
        milliseconds: ((widget.text.length + _tail) / widget.rate * 1000)
            .round(),
      );
    // The first fact waits for the card and the guide to arrive.
    _start = Timer(
      initialDelay ? widget.delay : const Duration(milliseconds: 120),
      () {
        if (!mounted) return;
        widget.onTyping(true);
        _clock.forward();
      },
    );
  }

  void finish() {
    _start?.cancel();
    _clock.value = 1;
    widget.onTyping(false);
  }

  @override
  void dispose() {
    _start?.cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final shown = _clock.value * (text.length + _tail);
    final full = shown.floor().clamp(0, text.length);
    final spans = <InlineSpan>[];
    // Settled letters, then a short tail of letters still fading in.
    spans.add(TextSpan(text: text.substring(0, (full - _tail).clamp(0, full))));
    for (var i = (full - _tail).clamp(0, full); i < full; i++) {
      final a = ((shown - i) / _tail).clamp(0.0, 1.0);
      spans.add(
        TextSpan(
          text: text[i],
          style: TextStyle(color: widget.style.color!.withValues(alpha: a)),
        ),
      );
    }
    // The rest is laid out but invisible, so the card never jumps in height.
    spans.add(
      TextSpan(
        text: text.substring(full),
        style: widget.style.copyWith(
          color: widget.style.color!.withValues(alpha: 0),
        ),
      ),
    );
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}
