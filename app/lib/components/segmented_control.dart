import 'package:material_ui/material_ui.dart';

import '../design_system/tokens_ext.dart';
import 'motion.dart';

/// Pill-shaped segmented control: a sliding accent thumb behind the selected
/// segment. Equal-width segments; labels wrap to two lines if they must.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  /// Smaller labels and less height (e.g. the mushaf's Page/Ayah switch).
  final bool compact;

  final List<({T value, String label})> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final index = segments.indexWhere((s) => s.value == selected);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(999),
      ),
      // No LayoutBuilder: centred onboarding pages measure this widget's
      // intrinsic height. The thumb is a Positioned.fill sized as a fraction.
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: easeOutStrong,
              alignment: Alignment(
                segments.length == 1
                    ? 0
                    : -1 + 2 * index / (segments.length - 1),
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / segments.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final s in segments)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: s.value == selected,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => onChanged(s.value),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 6 : 8,
                          vertical: compact ? 6 : 10,
                        ),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: (compact ? t.text.caption : t.text.labelM)
                              .copyWith(
                                color: s.value == selected
                                    ? c.onaccent
                                    : c.muted,
                              ),
                          child: Text(s.label, textAlign: TextAlign.center),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
