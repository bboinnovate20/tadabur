import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/screen_tint.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;

/// The memorisation methods (notes/memorisation-methods.md, 18 Nov 2026).
enum MemoriseMethod { ayahByAyah, fourSixSixFour, pageInThree }

/// Today's method: a single choice; the last one used is preselected.
class MemoriseMethodNotifier extends Notifier<MemoriseMethod> {
  static const storageKey = 'memorise.method';

  @override
  MemoriseMethod build() {
    final name = ref.read(sharedPreferencesProvider).getString(storageKey);
    return MemoriseMethod.values.firstWhere(
      (m) => m.name == name,
      orElse: () => MemoriseMethod.ayahByAyah,
    );
  }

  void pick(MemoriseMethod m) {
    state = m;
    ref.read(sharedPreferencesProvider).setString(storageKey, m.name);
  }
}

final memoriseMethodProvider =
    NotifierProvider<MemoriseMethodNotifier, MemoriseMethod>(
      MemoriseMethodNotifier.new,
    );

/// Memorise start (Figma 34): choose today's method. Sessions come next.
class MemoriseScreen extends ConsumerWidget {
  const MemoriseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final picked = ref.watch(memoriseMethodProvider);
    final methods = [
      (MemoriseMethod.ayahByAyah, l.memoriseAyahByAyah, l.memoriseForBeginners),
      (MemoriseMethod.fourSixSixFour, '4·6·6·4', l.memoriseForAnyone),
      (
        MemoriseMethod.pageInThree,
        l.memorisePageInThree,
        l.memoriseForDailyPage,
      ),
    ];
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back_rounded, color: c.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l.homeMemorise,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          t.space.gutter,
          8,
          t.space.gutter,
          MediaQuery.viewPaddingOf(context).bottom + 120,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l.memoriseMethod,
              style: t.text.labelM.copyWith(color: c.muted),
            ),
          ),
          for (final (i, (m, title, sub)) in methods.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MethodCard(
                title: title,
                sub: sub,
                selected: m == picked,
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(memoriseMethodProvider.notifier).pick(m);
                },
              ).enter(context, delay: Duration(milliseconds: 40 * i)),
            ),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });
  final String title, sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: easeOutStrong,
        decoration: ScreenTint.cardDecoration(context).copyWith(
          border: Border.all(
            color: selected ? c.accent : ScreenTint.edge(context),
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(t.radius.card),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 14,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          title,
                          style: t.text.labelL.copyWith(color: c.ink),
                        ),
                        Text(
                          sub,
                          style: t.text.caption.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      key: ValueKey(selected),
                      color: selected ? c.accent : c.muted,
                    ),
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
