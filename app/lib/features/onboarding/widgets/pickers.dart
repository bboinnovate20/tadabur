import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../design_system/tokens_ext.dart';

/// A flat, snapping wheel: [builder] gets each item's signed distance from the
/// centre (0 = selected), so items can fade and shift as they scroll.
class _FlatWheel extends StatefulWidget {
  const _FlatWheel({
    required this.count,
    required this.selected,
    required this.itemExtent,
    required this.onChanged,
    required this.builder,
    required this.semanticLabel,
  });

  final int count, selected;
  final double itemExtent;
  final ValueChanged<int> onChanged;
  final Widget Function(BuildContext context, int index, double distance)
  builder;
  final String Function(int index) semanticLabel;

  @override
  State<_FlatWheel> createState() => _FlatWheelState();
}

class _FlatWheelState extends State<_FlatWheel> {
  late final controller = FixedExtentScrollController(
    initialItem: widget.selected,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  double _position() =>
      controller.hasClients && controller.position.hasContentDimensions
      ? controller.offset / widget.itemExtent
      : widget.selected.toDouble();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      value: widget.semanticLabel(widget.selected),
      increasedValue: widget.selected + 1 < widget.count
          ? widget.semanticLabel(widget.selected + 1)
          : null,
      decreasedValue: widget.selected > 0
          ? widget.semanticLabel(widget.selected - 1)
          : null,
      onIncrease: widget.selected + 1 < widget.count
          ? () => controller.jumpToItem(widget.selected + 1)
          : null,
      onDecrease: widget.selected > 0
          ? () => controller.jumpToItem(widget.selected - 1)
          : null,
      child: ExcludeSemantics(
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: widget.itemExtent,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 1000,
          perspective: 0.0001,
          onSelectedItemChanged: (i) {
            HapticFeedback.selectionClick();
            widget.onChanged(i);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: widget.count,
            builder: (context, i) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => reduceMotion
                  ? controller.jumpToItem(i)
                  : controller.animateToItem(
                      i,
                      duration: const Duration(milliseconds: 420),
                      curve: easeOutStrong,
                    ),
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) =>
                    widget.builder(context, i, i - _position()),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 03: options on a curved track, the selected one large in the centre band.
class ArcPicker extends StatelessWidget {
  const ArcPicker({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  static const _height = 380.0, _extent = 62.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return SizedBox(
      height: _height,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: (_height - 56) / 2,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.accentsoft,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 60,
            child: SvgPicture.asset(
              'assets/onboarding/arc_track.svg',
              width: 60,
              height: _height,
            ),
          ),
          Positioned(
            right: 4,
            top: _height / 2 - 4,
            child: Container(
              width: 22,
              height: 8,
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned.fill(
            right: 60,
            child: _FlatWheel(
              count: labels.length,
              selected: selected,
              itemExtent: _extent,
              onChanged: onChanged,
              semanticLabel: (i) => labels[i],
              builder: (context, i, d) {
                final a = d.abs();
                // How selected this item is: 1 in the centre band, 0 one row away.
                // Everything follows the scroll position, so a label morphs
                // smoothly as it moves into (or out of) the band.
                final s = Curves.easeInOut.transform((1 - a).clamp(0.0, 1.0));
                final x = 8 + 10 * a * a;
                final opacity = math.max(0.25, 1 - 0.3 * a);
                final sans = t.text.bodyL.copyWith(color: c.muted);
                final serif = t.text.displayL.copyWith(
                  fontSize: 26,
                  height: 32 / 26,
                  letterSpacing: 0,
                  color: c.ink,
                );
                final ratio = sans.fontSize! / serif.fontSize!; // 17 / 26
                Widget label(TextStyle style, double scale, double alpha) =>
                    Opacity(
                      opacity: alpha,
                      child: Transform.scale(
                        scale: scale,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                    );
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: x),
                    child: Opacity(
                      opacity: opacity,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // The dot grows in and pushes the label right.
                          SizedBox(
                            width: 20 * s,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Transform.scale(
                                scale: s,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: c.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            // Figtree (muted, 17) cross-fades and scales into
                            // DM Serif (ink, 26).
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                if (s < 1)
                                  label(sans, 1 + (1 / ratio - 1) * s, 1 - s),
                                if (s > 0)
                                  label(serif, ratio + (1 - ratio) * s, s),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 05: minutes per day on a vertical wheel. The selected value sits on
/// a raised card with its unit; [hint] (e.g. "Steady") shows on its left.
class TimeWheel extends StatelessWidget {
  const TimeWheel({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.unit,
    required this.semanticLabel,
    this.hint,
    this.units,
    this.unitIndex = 0,
    this.onUnitChanged,
  });

  /// A second wheel beside the number in place of [unit]: one of [units]
  /// (e.g. "pages a day" | "pages a week"), [unitIndex] picked.
  final List<String>? units;
  final int unitIndex;
  final ValueChanged<int>? onUnitChanged;

  final List<int> values;
  final int selected;
  final ValueChanged<int> onChanged;
  final String unit;
  final String? hint;
  final String Function(int value) semanticLabel;

  static const _height = 340.0, _extent = 64.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    // The number column is centred 150 px into the 342-wide design.
    const numberAlign = Alignment(150 / 171 - 1, 0);
    return SizedBox(
      height: _height,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: (_height - 72) / 2,
            height: 72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.line),
                borderRadius: BorderRadius.circular(22),
                boxShadow: t.cardShadow,
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: easeOutStrong,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.9, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: hint == null
                    ? const SizedBox.shrink(key: ValueKey('no-hint'))
                    : Container(
                        key: ValueKey(hint),
                        // Beside the number, not over it: up to two lines.
                        constraints: const BoxConstraints(maxWidth: 96),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: c.goldsoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          hint!,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: t.text.labelM.copyWith(color: c.goldink),
                        ),
                      ),
              ),
            ),
          ),
          if (units == null)
            Positioned(
              left: 196,
              top: _height / 2 - 10,
              child: Text(unit, style: t.text.labelL.copyWith(color: c.accent)),
            )
          else
            Positioned(
              left: 190,
              right: 0,
              top: 0,
              bottom: 0,
              child: _FlatWheel(
                count: units!.length,
                selected: unitIndex,
                itemExtent: _extent,
                onChanged: (i) => onUnitChanged?.call(i),
                semanticLabel: (i) => units![i],
                builder: (context, i, d) {
                  final s = Curves.easeInOut.transform(
                    (1 - d.abs()).clamp(0.0, 1.0),
                  );
                  return Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: Opacity(
                        opacity: 0.4 + 0.6 * s,
                        child: Text(
                          units![i],
                          style: t.text.labelL.copyWith(
                            color: Color.lerp(c.muted, c.accent, s),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            right: units == null ? 0 : null,
            width: units == null ? null : 190,
            child: _FlatWheel(
              count: values.length,
              selected: values.indexOf(selected),
              itemExtent: _extent,
              onChanged: (i) => onChanged(values[i]),
              semanticLabel: (i) => semanticLabel(values[i]),
              builder: (context, i, d) {
                final a = d.abs();
                // Same continuous morph as the arc picker: a number grows from
                // 22 to 44 and turns from muted to accent as it reaches the card.
                final s = Curves.easeInOut.transform((1 - a).clamp(0.0, 1.0));
                final big = t.text.displayXL.copyWith(
                  fontSize: 44,
                  height: 52 / 44,
                );
                final opacity = a <= 1
                    ? 1 - 0.35 * a
                    : math.max(0.3, 0.65 - 0.35 * (a - 1));
                return Align(
                  // Beside a unit wheel the number column is 190 wide, its
                  // centre still 150 px in.
                  alignment: units == null
                      ? numberAlign
                      : const Alignment(150 / 95 - 1, 0),
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: 0.5 + 0.5 * s,
                      child: Text(
                        '${values[i]}',
                        style: big.copyWith(
                          color: Color.lerp(c.muted, c.accent, s),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
