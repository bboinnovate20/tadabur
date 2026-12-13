import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../hadith/hadith_detail.dart' show hadithRoute;
import '../profile/profile_widgets.dart';
import '../share/share_cards.dart' show showShareCard;
import 'lookback.dart';
import 'lookback_story.dart';

/// "10 January 2027": the day the running period's look-back is ready.
String lookbackReady(BuildContext context, DateTime day) =>
    AppLocalizations.of(context).lookbackCheck(
      DateFormat.yMMMMd(Localizations.localeOf(context).toString()).format(day),
    );

/// The one Home and Profile name: a look-back not opened yet, the longest
/// period first, else the month's. Null when none has anything in it.
Lookback? newestLookback(List<Lookback> all, Set<String> seen) {
  final ready = all.where((b) => b.stories.isNotEmpty).toList();
  for (final b in ready.reversed) {
    if (!seen.contains(b.period.id)) return b;
  }
  return ready.firstOrNull;
}

/// On Home and Profile: opens the newest look-back, or says when to check
/// back.
class LookbackCard extends ConsumerWidget {
  const LookbackCard({super.key, this.toList = false});

  /// Always opens the list (Profile).
  final bool toList;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final all = ref.watch(lookbacksProvider);
    final newest = newestLookback(all, ref.watch(lookbacksSeenProvider));
    return StatCard(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push(
          toList || newest == null
              ? '/lookbacks'
              : '/lookbacks/${newest.period.kind.name}',
        );
      },
      child: Row(
        spacing: 14,
        children: [
          const LookbackMark(size: 34),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  toList ? l.lookbackTitle : l.lookbackOne,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                Text(
                  newest == null
                      ? lookbackReady(context, all.first.period.next)
                      : lookbackName(l, newest.period),
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.muted),
        ],
      ),
    );
  }
}

/// A round night-sky mark with three story bars.
class LookbackMark extends StatelessWidget {
  const LookbackMark({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [c.hero1, c.hero2]),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: size * 0.08,
        children: [
          for (final h in const [0.24, 0.44, 0.34])
            Container(
              width: size * 0.1,
              height: size * h,
              decoration: BoxDecoration(
                color: c.goldhi,
                borderRadius: BorderRadius.circular(size * 0.05),
              ),
            ),
        ],
      ),
    );
  }
}

/// Every look-back: the last month, Hijri year and year, and the day the
/// next of each is ready.
class LookbacksScreen extends ConsumerWidget {
  const LookbacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final all = ref.watch(lookbacksProvider);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(
          l.lookbackTitle,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          for (final (i, b) in all.indexed) ...[
            if (i > 0) const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                switch (b.period.kind) {
                  LookbackKind.month => l.progressMonth,
                  LookbackKind.hijriYear => l.lookbackKindHijri,
                  LookbackKind.year => l.lookbackKindYear,
                },
                style: t.text.labelM.copyWith(color: c.muted),
              ),
            ),
            if (b.stories.isNotEmpty) ...[
              _ReadyCard(b.period),
              const SizedBox(height: 10),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                spacing: 8,
                children: [
                  Icon(Icons.event_rounded, size: 18, color: c.muted),
                  Expanded(
                    child: Text(
                      lookbackReady(context, b.period.next),
                      style: t.text.bodyM.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadyCard extends StatelessWidget {
  const _ReadyCard(this.period);
  final LookbackPeriod period;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push('/lookbacks/${period.kind.name}');
        },
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radius.card),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.hero1, c.hero2],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      lookbackName(l, period),
                      style: t.text.displayM.copyWith(color: c.onhero),
                    ),
                    Text(
                      lookbackDates(context, period),
                      style: t.text.caption.copyWith(
                        color: c.onhero.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_circle_fill_rounded, color: c.goldhi, size: 36),
            ],
          ),
        ),
      ),
    );
  }
}

/// The story player: tap right or left to move, hold to pause, swipe down to
/// close. With reduced motion it only moves on a tap.
class LookbackPlayer extends ConsumerStatefulWidget {
  const LookbackPlayer({super.key, required this.kind});
  final LookbackKind kind;

  @override
  ConsumerState<LookbackPlayer> createState() => _LookbackPlayerState();
}

class _LookbackPlayerState extends ConsumerState<LookbackPlayer>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..addStatusListener(_onStatus);

  /// Kept from the first build: reading elsewhere must not reshuffle it.
  Lookback? _lookback;
  var _at = 0;
  var _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus s) {
    if (s == AnimationStatus.completed) _move(1);
  }

  void _play() {
    if (!_still) _clock.forward();
  }

  void _move(int by) {
    final count = _lookback?.stories.length ?? 0;
    final to = _at + by;
    // The last card stays until it is closed.
    if (to < 0 || to >= count) return;
    setState(() => _at = to);
    _clock.value = 0;
    _play();
  }

  Future<void> _share(Lookback b) async {
    _clock.stop();
    final story = b.stories[_at];
    await showShareCard(
      context,
      card: (name) =>
          LookbackShareCard(period: b.period, story: story, name: name),
    );
    if (mounted) _play();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    var b = _lookback;
    if (b == null) {
      final now = ref
          .watch(lookbacksProvider)
          .where((x) => x.period.kind == widget.kind)
          .first;
      if (now.stories.isNotEmpty) {
        b = _lookback = now;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref.read(lookbacksSeenProvider.notifier).see(now.period.id);
          _play();
        });
      }
    }
    if (b == null) return const LookbacksScreen();
    final lookback = b;
    final story = lookback.stories[_at];
    final pad = MediaQuery.viewPaddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF1B1547),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3B318F), Color(0xFF1B1547)],
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: pad.top + 10),
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (_, _) => Row(
                      spacing: 4,
                      children: [
                        for (var i = 0; i < lookback.stories.length; i++)
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: i < _at || i == _at && _still
                                    ? 1
                                    : i == _at
                                    ? _clock.value
                                    : 0,
                                minHeight: 3,
                                color: Colors.white,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 4, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        lookbackName(l, lookback.period),
                        style: t.text.labelM.copyWith(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Semantics(
                    container: true,
                    onIncrease: () => _move(1),
                    onDecrease: () => _move(-1),
                    value: '${_at + 1} / ${lookback.stories.length}',
                    increasedValue: l.lookbackNext,
                    decreasedValue: l.lookbackPrevious,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) =>
                          _move(d.localPosition.dx < box.maxWidth / 3 ? -1 : 1),
                      onLongPressStart: (_) => _clock.stop(),
                      onLongPressEnd: (_) => _play(),
                      onVerticalDragEnd: (d) {
                        if ((d.primaryVelocity ?? 0) > 300) context.pop();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 16,
                        ),
                        child: AnimatedSwitcher(
                          duration: _still
                              ? Duration.zero
                              : const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeOutCubic,
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: ScaleTransition(
                              scale: Tween(begin: 0.96, end: 1.0).animate(a),
                              child: child,
                            ),
                          ),
                          child: Center(
                            key: ValueKey(_at),
                            child: FittedBox(
                              child: LookbackStoryBody(
                                period: lookback.period,
                                story: story,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, pad.bottom + 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    if (story.kind == LookbackStoryKind.hadith)
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          _clock.stop();
                          context.push(
                            hadithRoute(int.tryParse(story.top.first.$1) ?? 0),
                          );
                        },
                        child: Text(l.hadithOpen),
                      ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.goldhi,
                        foregroundColor: const Color(0xFF241C56),
                      ),
                      onPressed: () => _share(lookback),
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: Text(l.readerShare),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
