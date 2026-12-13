import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens_ext.dart';
import 'motion.dart';

/// The Figma "Option row": icon tile, title + subtitle, and a check box.
/// Selected rows get the soft accent fill and a 1 px accent border.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final radius = BorderRadius.circular(t.radius.card);
    return Semantics(
      button: true,
      selected: selected,
      child: PressScale(
        child: Material(
          color: selected ? c.accentsoft : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: selected ? c.accent : c.line, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? c.accent : c.bg,
                      borderRadius: BorderRadius.circular(selected ? 17 : 12),
                    ),
                    child: SvgPicture.asset(
                      selected
                          ? 'assets/onboarding/option_icon_selected.svg'
                          : 'assets/onboarding/option_icon.svg',
                      width: 20,
                      height: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: t.text.labelL.copyWith(color: c.ink),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: t.text.caption.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: selected ? 26 : 24,
                    height: selected ? 26 : 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? c.accent : null,
                      borderRadius: BorderRadius.circular(selected ? 15 : 8),
                      border: selected
                          ? null
                          : Border.all(color: c.line, width: 1.5),
                    ),
                    child: selected
                        ? SvgPicture.asset(
                            'assets/onboarding/check.svg',
                            width: 14,
                            height: 14,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
