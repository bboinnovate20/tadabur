import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens.g.dart';
import '../design_system/tokens_ext.dart';
import '../features/quran/quran_sheet.dart';
import '../l10n/generated/app_localizations.dart';
import 'theme_providers.dart';

/// The app's themes as small previews (like the reader's Theme row in Figma):
/// Light, Tahajjud and Fajr Clay. Picking one applies it and closes.
Future<void> showThemeSheet(BuildContext context) => showQuranSheet<void>(
  context: context,
  title: AppLocalizations.of(context).themeTitle,
  heightFactor: 0.5,
  builder: (_) => const _ThemeSheet(),
);

class _ThemeSheet extends ConsumerWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final picked = ref.watch(appThemeProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 24,
      ),
      child: Row(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (theme, name, colours) in [
            (AppTheme.light, l.themeLight, tadabrLightColors),
            (AppTheme.tahajjud, l.themeTahajjud, tadabrDarkColors),
            (AppTheme.fajrClay, l.themeFajrClay, fajrClayLightColors),
          ])
            Expanded(
              child: _Preview(
                name: name,
                colours: colours,
                selected: picked == theme,
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(appThemeProvider.notifier).set(theme);
                  Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.name,
    required this.colours,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final TadabrColorTokens colours;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final p = colours;
    Widget bar(double width, Color colour, {double height = 6}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(height),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          spacing: 10,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 78,
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? c.accent : c.line,
                      width: selected ? 3 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 6,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        spacing: 6,
                        children: [
                          Icon(
                            Icons.brightness_5_rounded,
                            size: 12,
                            color: p.gold,
                          ),
                          bar(36, p.ink),
                        ],
                      ),
                      bar(52, p.ink),
                      bar(34, p.muted, height: 4),
                      bar(44, p.muted, height: 4),
                    ],
                  ),
                ),
                if (selected)
                  PositionedDirectional(
                    top: -6,
                    end: -6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: c.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: c.onaccent,
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              name,
              textAlign: TextAlign.center,
              style: t.text.labelL.copyWith(color: selected ? c.ink : c.muted),
            ),
          ],
        ),
      ),
    );
  }
}
