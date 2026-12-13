import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../audio/quran_player.dart';
import 'quran_sheet.dart';
import 'reading_settings.dart';
import 'tajweed.dart';

/// Plays the colour key's bundled example clips. A seam so tests can fake it.
abstract class ClipPlayer {
  Future<void> play(String asset);
  Future<void> stop();
}

class JustAudioClipPlayer implements ClipPlayer {
  ja.AudioPlayer? _p;

  @override
  Future<void> play(String asset) async {
    final p = _p ??= ja.AudioPlayer();
    await p.setAsset(asset);
    await p.play();
  }

  @override
  Future<void> stop() async => _p?.stop();

  Future<void> dispose() async => _p?.dispose();
}

final clipPlayerProvider = Provider<ClipPlayer>((ref) {
  final p = JustAudioClipPlayer();
  ref.onDispose(p.dispose);
  return p;
});

/// Plays [rule]'s example, pausing the recitation first.
Future<void> playTajweedExample(WidgetRef ref, TajweedRule rule) async {
  final ex = (await ref.read(tajweedExamplesProvider.future))[rule];
  if (ex == null) return;
  if (ref.read(quranPlayerProvider)?.playing ?? false) {
    await ref.read(quranPlayerProvider.notifier).pause();
  }
  await ref.read(clipPlayerProvider).play(ex.clip);
}

/// The tajweed colour key (one for every font and the mushaf page). Tap a
/// rule for its example, heard straight away. [caption] says where the
/// colours on screen come from.
Future<void> showTajweedKey(BuildContext context, {String? caption}) =>
    showQuranSheet<void>(
      reader: true,
      context: context,
      title: AppLocalizations.of(context).mushafColourKey,
      action: AppLocalizations.of(context).readerDone,
      builder: (context) => _RuleList(
        rules: TajweedRule.values,
        expandFirst: false,
        caption: caption,
      ),
    );

/// The reader theme the key and examples are coloured for.
ReaderTheme _theme(BuildContext context, WidgetRef ref) =>
    ref.watch(readingSettingsProvider).themeFor(Theme.of(context).brightness);

/// The rule(s) on a tapped coloured letter, with the first one's example
/// playing.
Future<void> showTajweedRules(BuildContext context, List<TajweedRule> rules) =>
    showQuranSheet<void>(
      reader: true,
      context: context,
      title: AppLocalizations.of(context).readerTajweed,
      action: AppLocalizations.of(context).readerDone,
      builder: (context) => _RuleList(rules: rules, expandFirst: true),
    );

class _RuleList extends ConsumerWidget {
  const _RuleList({
    required this.rules,
    required this.expandFirst,
    this.caption,
  });
  final List<TajweedRule> rules;
  final bool expandFirst;

  /// Where the colours come from, under the key.
  final String? caption;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    shrinkWrap: true,
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      MediaQuery.viewPaddingOf(context).bottom + 16,
    ),
    children: [
      for (final (i, r) in rules.indexed)
        TajweedRuleTile(rule: r, initiallyOpen: expandFirst && i == 0),
      if (caption != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            caption!,
            style: context.tokens.text.caption.copyWith(
              color: context.tokens.color.muted,
            ),
          ),
        ),
    ],
  );
}

/// One rule: colour, name, what it means; open, its example and clip.
class TajweedRuleTile extends ConsumerStatefulWidget {
  const TajweedRuleTile({
    super.key,
    required this.rule,
    this.initiallyOpen = false,
  });
  final TajweedRule rule;
  final bool initiallyOpen;

  @override
  ConsumerState<TajweedRuleTile> createState() => _TajweedRuleTileState();
}

class _TajweedRuleTileState extends ConsumerState<TajweedRuleTile> {
  late var _open = widget.initiallyOpen;

  /// Kept from the start: providers can't be read while disposing.
  late final ClipPlayer _clips;

  @override
  void initState() {
    super.initState();
    _clips = ref.read(clipPlayerProvider);
    if (_open) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => playTajweedExample(ref, widget.rule),
      );
    }
  }

  @override
  void dispose() {
    _clips.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final r = widget.rule;
    final colour = r.colour(_theme(context, ref));
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _open = !_open);
              if (_open) playTajweedExample(ref, r);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: CircleAvatar(radius: 7, backgroundColor: colour),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.title(l),
                          style: t.text.labelL.copyWith(color: c.ink),
                        ),
                        Text(
                          r.subtitle(l),
                          style: t.text.caption.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    r.arabic,
                    textDirection: TextDirection.rtl,
                    style: t.text.caption.copyWith(color: colour),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: easeOutStrong,
            alignment: Alignment.topCenter,
            child: _open
                ? _Example(rule: r)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _Example extends ConsumerWidget {
  const _Example({required this.rule});
  final TajweedRule rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final ex = ref.watch(tajweedExamplesProvider).value?[rule];
    final theme = _theme(context, ref);
    final colour = rule.colour(theme);
    if (ex == null) return const SizedBox(width: double.infinity);
    // The rule's own letters in its colour; tafkhīm (not in QF's markup)
    // colours the whole example.
    final own = ex.spans.where((s) => s.rule == rule).toList();
    final runs = own.isEmpty
        ? [
            (text: ex.text, rules: [rule]),
          ]
        : tajweedRuns(ex.text, own);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: colour.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colour.withValues(alpha: 0.3)),
      ),
      child: Row(
        spacing: 8,
        children: [
          IconButton.filled(
            tooltip: l.readerPlay,
            style: IconButton.styleFrom(backgroundColor: colour),
            icon: const Icon(Icons.replay_rounded, color: Colors.white),
            onPressed: () => playTajweedExample(ref, rule),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      for (final run in runs)
                        TextSpan(
                          text: run.text,
                          style: run.rules.isEmpty
                              ? null
                              : TextStyle(color: run.rules.first.colour(theme)),
                        ),
                    ],
                  ),
                  textDirection: TextDirection.rtl,
                  style: t.text.arabicL.copyWith(
                    // The examples' colours are on the Uthmani text, which
                    // the pack pairs with Scheherazade New.
                    fontFamily: 'Scheherazade New',
                    color: c.ink,
                    fontSize: 30,
                  ),
                ),
                Text(
                  '${ex.surah}:${ex.ayah} · $reciterName',
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
