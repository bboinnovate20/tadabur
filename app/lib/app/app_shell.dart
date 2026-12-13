import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../components/motion.dart';
import '../components/platform/app_motion.dart';
import '../components/platform/app_surface.dart';
import '../components/screen_tint.dart';
import '../design_system/tokens_ext.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';

/// The app after onboarding: Home, Quran, Hadith, Routine (dua cards and
/// reminders) and Profile (goals and progress) behind a floating tab bar (icon over name). Each tab keeps its own navigation stack and scroll.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  /// The router's shell: shows the current tab and switches between them.
  final StatefulNavigationShell shell;

  void _select(WidgetRef ref, int i) {
    HapticFeedback.selectionClick();
    if (i == shell.currentIndex) {
      // Tapping the current tab again scrolls it to the top.
      final c = switch (i) {
        0 => ref.read(homeScrollProvider),
        1 => ref.read(quranScrollProvider),
        _ => null,
      };
      if (c != null && c.hasClients) {
        c.animateTo(
          0,
          duration: const Duration(milliseconds: 420),
          curve: easeOutStrong,
        );
      }
    }
    shell.goBranch(i, initialLocation: i == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tabs = [
      ('tab_home', l.tabHome),
      ('tab_quran', l.tabQuran),
      ('tab_hadith', l.tabHadith),
      ('tab_routine', l.tabRoutine),
      ('tab_profile', l.tabProfile),
    ];
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Stack(
        children: [
          shell,
          Positioned(
            left: 12,
            right: 12,
            bottom: MediaQuery.viewPaddingOf(context).bottom + tabBarLift,
            child: _TabBar(
              tabs: tabs,
              index: shell.currentIndex,
              onSelect: (i) => _select(ref, i),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gap between the tab bar and the system bar.
const tabBarLift = 2.0;

/// Gold, the secondary brand colour (dark mode `gold`), behind the active
/// tab's icon.
const _activePill = Color(0xFFE2C06B);

/// The active tab's name on the gold pill (light-mode ink), 9:1.
const _onPill = Color(0xFF1C1A33);

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tabs,
    required this.index,
    required this.onSelect,
  });

  final List<(String, String)> tabs;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final light = t.brightness == Brightness.light;
    // On glass the bar shows what's behind it, so labels use the ink colour.
    final glass = glassEnabled(context);
    final bar = light ? c.ink : c.surface;
    final onBar = glass ? c.ink : (light ? c.bg : c.ink);
    // The active tab: a solid deep-purple pill with a white label, readable
    // on the solid bar and on glass, in light and dark mode.
    const pill = _activePill;
    return AppSurface(
      radius: 36,
      fallback: (child) => _solid(context, bar, light, child),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: _row(context, onBar, pill),
      ),
    );
  }

  Widget _solid(BuildContext context, Color bar, bool light, Widget child) {
    final c = context.tokens.color;
    return Container(
      decoration: BoxDecoration(
        color: bar,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: light ? c.bg : c.line),
        boxShadow: [
          BoxShadow(
            color: c.hero1.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _row(BuildContext context, Color onBar, Color pill) {
    final t = context.tokens;
    // One pill slides to the selected tab on an Expressive spring (it may
    // overshoot a little and settle). Reduced motion: it jumps.
    final spring = AppMotion.curve(AppMotion.move);
    final still = MediaQuery.disableAnimationsOf(context);
    const gap = 2.0;
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - gap * (tabs.length - 1)) / tabs.length;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: still ? Duration.zero : spring.duration,
              curve: spring,
              left: index * (w + gap),
              width: w,
              top: 0,
              bottom: 0,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: _activePill,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                ),
              ),
            ),
            _labels(context, t, onBar),
          ],
        );
      },
    );
  }

  Widget _labels(BuildContext context, TadabrTokens t, Color onBar) {
    return Row(
      spacing: 2,
      children: [
        for (var i = 0; i < tabs.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              label: tabs[i].$2,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: SizedBox(
                  height: 52,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 2,
                    children: [
                      Image.asset(
                        'assets/home/${tabs[i].$1}.png',
                        width: 24,
                        height: 24,
                      ),
                      MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.2,
                        child: Text(
                          tabs[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: t.text.labelM.copyWith(
                            fontSize: 11,
                            height: 1.2,
                            // Dark ink on the gold pill in both modes.
                            color: i == index ? _onPill : onBar,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Stands in for a tab that isn't built yet.
class TabPlaceholder extends StatelessWidget {
  const TabPlaceholder({super.key, required this.tab});

  /// 2 = Hadith, 3 = Community.
  final int tab;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return ColoredBox(
      color: ScreenTint.bg(context),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(t.space.gutter, 12, t.space.gutter, 0),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Text(
              tab == 2 ? l.tabHadith : l.tabCommunity,
              style: t.text.displayL.copyWith(color: t.color.ink),
            ),
          ),
        ),
      ),
    );
  }
}
