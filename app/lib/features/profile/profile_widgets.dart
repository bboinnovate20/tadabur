import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../design_system/tokens_ext.dart';

/// A rounded card on the screen tint, tappable when [onTap] is given.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = Ink(
      padding: const EdgeInsets.all(18),
      decoration: ScreenTint.cardDecoration(context),
      child: child,
    );
    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap!();
        },
        child: body,
      ),
    );
  }
}

/// A card's title, with an optional trailing widget (a switch, a chevron).
class StatTitle extends StatelessWidget {
  const StatTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Expanded(
          child: Text(text, style: t.text.labelL.copyWith(color: t.color.ink)),
        ),
        ?trailing,
      ],
    );
  }
}

/// "Share" on a card (as in Atoms): opens the card as a share image.
class ShareChip extends StatelessWidget {
  const ShareChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: c.accentsoft,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text(label, style: t.text.labelM.copyWith(color: c.ink)),
              Icon(Icons.ios_share_rounded, size: 18, color: c.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// The large number a card leads with, and what it counts.
class BigNumber extends StatelessWidget {
  const BigNumber({super.key, required this.value, this.caption});

  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          value,
          style: t.text.displayXL.copyWith(color: c.ink, height: 1.1),
        ),
        if (caption != null)
          Text(caption!, style: t.text.bodyM.copyWith(color: c.muted)),
      ],
    );
  }
}

/// Bars for a run of days (or weeks), the last one highlighted as the
/// current. [labels] sit under the bars.
class DayBars extends StatelessWidget {
  const DayBars({
    super.key,
    required this.values,
    required this.labels,
    this.target,
    this.height = 120,
    this.highlightLast = true,
  });

  final List<int> values;
  final List<String> labels;

  /// A goal's target: bars at or past it are full colour.
  final int? target;
  final double height;
  final bool highlightLast;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final top = [...values, target ?? 0, 1].reduce((a, b) => a > b ? a : b);
    final thin = values.length > 14;
    return Column(
      spacing: 6,
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: thin ? 2 : 6,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: values[i] / top),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (_, f, _) => Container(
                      height: values[i] == 0
                          ? 4
                          : (height * f).clamp(4, height),
                      decoration: BoxDecoration(
                        color: values[i] == 0
                            ? c.line
                            : highlightLast && i == values.length - 1 ||
                                  target != null && values[i] >= target!
                            ? c.accent
                            : c.accent.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(thin ? 2 : 6),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Row(
          spacing: thin ? 2 : 6,
          children: [
            for (final label in labels)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
