import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/tadabr_button.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import '../profile/stats.dart' show activeDaysProvider;
import 'badges.dart';

/// The badge stage's colours (Figma "14 Milestone"): night purple whatever
/// the theme, gold light from above.
const stageTop = Color(0xFF2B2468);
const stageBottom = Color(0xFF110E24);
const _gold = Color(0xFFE2C06B);
const _goldhi = Color(0xFFF6E2A8);
const _lilac = Color(0xFFA99DFF);
const _onStage = Color(0xFFF3F0FF);

/// The badge on the stage; tapped, once earned, it shares.
const _badgeSize = 230.0;

/// Opens the celebration for [badge]; [habit]: earned by completing a habit.
Future<void> showBadgeCelebration(
  BuildContext context,
  BadgeId badge, {
  bool habit = false,
}) => Navigator.of(context, rootNavigator: true).push(
  PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => BadgeCelebration(badge: badge, habit: habit),
    transitionsBuilder: (_, a, _, child) =>
        FadeTransition(opacity: a, child: child),
  ),
);

/// Figma 14 / 14b: the stage dims in, the badge drops in with a
/// soft spring (one haptic as it lands), confetti drifts down, then the claim
/// panel slides up. Reduced motion: no confetti or bounce, everything fades.
class BadgeCelebration extends ConsumerStatefulWidget {
  const BadgeCelebration({super.key, required this.badge, this.habit = false});
  final BadgeId badge;
  final bool habit;

  @override
  ConsumerState<BadgeCelebration> createState() => _BadgeCelebrationState();
}

class _BadgeCelebrationState extends ConsumerState<BadgeCelebration>
    with TickerProviderStateMixin {
  late final _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  var _panel = false;
  Timer? _panelTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_drop.isAnimating || _drop.isCompleted) return;
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _drop.value = 1;
      _panel = true;
      unawaited(HapticFeedback.mediumImpact());
      return;
    }
    unawaited(_drop.forward().then((_) => HapticFeedback.heavyImpact()));
    unawaited(_confetti.forward());
    _panelTimer = Timer(const Duration(milliseconds: 1500), _showPanel);
  }

  void _showPanel() {
    if (mounted && !_panel) setState(() => _panel = true);
  }

  @override
  void dispose() {
    _panelTimer?.cancel();
    _drop.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _claim({bool view = false}) {
    unawaited(HapticFeedback.selectionClick());
    ref.read(badgesProvider.notifier).seen(widget.badge);
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    if (view) unawaited(router.push('/badges'));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final b = widget.badge;
    final day = ref.watch(badgesProvider).earned[b];
    final locale = Localizations.localeOf(context).toString();
    final earned = day == null
        ? null
        : DateFormat.yMMMd(locale).format(DateTime.parse(day));
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.viewPaddingOf(context);
    return Scaffold(
      backgroundColor: stageBottom,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showPanel,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [stageTop, stageBottom],
                ),
              ),
            ),
            // The spotlight from above.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -1.1),
                  radius: 1.1,
                  colors: [Color(0x40FFF3D0), Color(0x00FFF3D0)],
                ),
              ),
            ),
            if (widget.habit)
              Positioned(
                top: pad.top + 28,
                left: 24,
                right: 24,
                child: Text(
                  l.badgeHabitDoneTitle,
                  textAlign: TextAlign.center,
                  style: t.text.labelL.copyWith(color: _onStage, fontSize: 18),
                ),
              ),
            // The badge, upper third.
            Positioned(
              top: size.height * 0.16,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _drop,
                    builder: (context, child) {
                      final v = Curves.elasticOut.transform(_drop.value);
                      return Transform.translate(
                        offset: Offset(0, (1 - v) * -size.height * 0.4),
                        child: Opacity(
                          opacity: _drop.value.clamp(0, 1),
                          child: child,
                        ),
                      );
                    },
                    child: GestureDetector(
                      onTap: day == null
                          ? null
                          : () => shareBadge(context, b, day),
                      child: Image.asset(
                        b.image(earned: true),
                        width: _badgeSize,
                        height: _badgeSize,
                        semanticLabel: b.title(l),
                      ),
                    ),
                  ),
                  if (b.days case final days?)
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: days),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 1200),
                      curve: easeOutStrong,
                      builder: (_, n, _) => Text(
                        '$n',
                        style: const TextStyle(
                          fontFamily: 'DM Serif Display',
                          fontSize: 96,
                          height: 1,
                          color: _gold,
                        ),
                      ),
                    ),
                  if (b.days != null)
                    Text(
                      '${l.badgeDayStreak} · دَوَام',
                      style: t.text.overline.copyWith(color: _gold),
                    ),
                ],
              ),
            ),
            if (!MediaQuery.disableAnimationsOf(context))
              IgnorePointer(
                child: CustomPaint(painter: _Confetti(_confetti, size)),
              ),
            // The claim panel.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 420),
              curve: easeOutStrong,
              left: 0,
              right: 0,
              bottom: _panel ? 0 : -420,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _panel ? 1 : 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(24, 28, 24, pad.bottom + 20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1C1838),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      if (earned != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _gold.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            l.badgeEarnedOn(earned),
                            style: t.text.labelM.copyWith(color: _goldhi),
                          ),
                        ),
                      Text(
                        b.title(l),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'DM Serif Display',
                          fontSize: 34,
                          color: _goldhi,
                        ),
                      ),
                      Text(
                        b.how(l),
                        textAlign: TextAlign.center,
                        style: t.text.bodyL.copyWith(
                          color: _onStage.withValues(alpha: 0.8),
                        ),
                      ),
                      if (widget.habit || b.habits) const _LastWeek(),
                      const SizedBox(height: 4),
                      TadabrButton(
                        label: l.badgeViewAll,
                        kind: TadabrButtonKind.onHero,
                        onPressed: () => _claim(view: true),
                      ),
                      TadabrButton(
                        label: l.badgeBackButton,
                        kind: TadabrButtonKind.text,
                        textColor: _lilac,
                        onPressed: _claim,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gold, white and lilac confetti bursting from behind the badge, then
/// drifting down.
class _Confetti extends CustomPainter {
  _Confetti(this.t, this.screen) : super(repaint: t);
  final Animation<double> t;
  final Size screen;

  static final _bits = () {
    final r = math.Random(3);
    return [
      for (var i = 0; i < 70; i++)
        (
          angle: -math.pi * r.nextDouble(),
          speed: 0.35 + r.nextDouble() * 0.65,
          spin: r.nextDouble() * 6,
          colour: [_gold, _goldhi, Colors.white, _lilac][i % 4],
          w: 6 + r.nextDouble() * 6,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v == 0 || v == 1) return;
    final origin = Offset(
      size.width / 2,
      screen.height * 0.16 + _badgeSize / 2,
    );
    final paint = Paint();
    for (final b in _bits) {
      final burst = Curves.easeOut.transform((v * 2.2).clamp(0, 1));
      final d = burst * b.speed * size.width * 0.55;
      final fall = v * v * size.height * 0.5;
      final p =
          origin +
          Offset(math.cos(b.angle) * d, math.sin(b.angle) * d * 0.8 + fall);
      paint.color = b.colour.withValues(alpha: (1 - v).clamp(0, 1));
      canvas
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(b.spin + v * 8)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: b.w, height: b.w * 0.45),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti old) => false;
}

/// A short "Habit completed" at the top of the screen, gone by itself.
void showHabitDone(BuildContext context) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final l = AppLocalizations.of(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) =>
        _Toast(text: l.badgeHabitDone, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
  unawaited(HapticFeedback.lightImpact());
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.onDone});
  final String text;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> {
  var _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    _timer = Timer(const Duration(milliseconds: 1900), () {
      if (mounted) setState(() => _shown = false);
      _timer = Timer(const Duration(milliseconds: 300), widget.onDone);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Positioned(
      top: MediaQuery.viewPaddingOf(context).top + 12,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 280),
            curve: easeOutStrong,
            offset: _shown ? Offset.zero : const Offset(0, -0.6),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: _shown ? 1 : 0,
              child: Material(
                color: c.ink,
                shape: const StadiumBorder(),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Icon(Icons.check_circle_rounded, color: c.gold, size: 20),
                      Text(
                        widget.text,
                        style: t.text.labelL.copyWith(color: c.bg),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Atoms' row of the last seven days: a filled circle on each day a habit
/// was done, today last.
class _LastWeek extends ConsumerWidget {
  const _LastWeek();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final days = ref.watch(activeDaysProvider);
    final today = dayOf(ref.watch(clockProvider)());
    final locale = Localizations.localeOf(context).toString();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        for (var i = 6; i >= 0; i--)
          () {
            final d = DateTime(today.year, today.month, today.day - i);
            final on = days.contains(dayKey(d));
            return Column(
              spacing: 6,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? _gold : null,
                    border: Border.all(
                      color: on ? _gold : _onStage.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: on
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: stageBottom,
                        )
                      : null,
                ),
                Text(
                  DateFormat.E(locale).format(d),
                  style: t.text.caption.copyWith(
                    color: _onStage.withValues(alpha: i == 0 ? 1 : 0.7),
                  ),
                ),
              ],
            );
          }(),
      ],
    );
  }
}
