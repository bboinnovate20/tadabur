import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../components/segmented_control.dart';
import '../../../components/tadabr_button.dart';
import '../../../components/toggle_row.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../goals/notifications.dart';
import '../onboarding_data.dart';
import '../onboarding_state.dart';
import '../widgets/onboarding_frame.dart';

/// 06 Your first task: two ayat from the catalog fixture, read together.
class FirstTaskScreen extends ConsumerWidget {
  const FirstTaskScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final n = ref.read(onboardingProvider.notifier);
    final quran = ref.watch(onboardingQuranProvider).value;
    void finish(bool done) {
      n.update((a) => a.copyWith(firstTaskDone: done));
      n.next();
    }

    return OnboardingPage(
      spacing: 28,
      title: l.onbTaskTitle,
      content: [
        if (quran != null)
          OnboardingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      '${quran.taskSurahName} ${quran.taskRef}'.toUpperCase(),
                      style: t.text.overline.copyWith(color: c.accent),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: c.accentsoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l.onbTaskPill(quran.taskAyat.length),
                        style: t.text.labelM.copyWith(color: c.accent),
                      ),
                    ),
                  ],
                ),
                for (final (i, a) in quran.taskAyat.indexed) ...[
                  const SizedBox(height: 14),
                  Text(
                    a.text,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: t.text.arabicL.copyWith(color: c.ink),
                  ).enter(
                    context,
                    delay: Duration(milliseconds: 380 + 120 * i),
                    dy: 14,
                    duration: const Duration(milliseconds: 520),
                  ),
                ],
                const SizedBox(height: 14),
                Divider(height: 1, color: c.line),
                for (final (i, a) in quran.taskAyat.indexed) ...[
                  const SizedBox(height: 14),
                  Text(
                    '${a.ayah}  ${a.translation}',
                    style: t.text.bodyM.copyWith(color: c.ink),
                  ).enter(
                    context,
                    delay: Duration(milliseconds: 620 + 90 * i),
                    dy: 10,
                    duration: const Duration(milliseconds: 460),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  quran.translationName,
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ).enter(
            context,
            delay: const Duration(milliseconds: 160),
            dy: 32,
            scaleFrom: 0.97,
            duration: const Duration(milliseconds: 600),
          ),
        // Recitation audio arrives with the audio feature (no audio package yet).
        _AudioPill(
          reciter: l.onbTaskReciter,
          onPlay: () => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l.onbAudioLater))),
        ).enter(
          context,
          delay: const Duration(milliseconds: 780),
          dy: 24,
          duration: const Duration(milliseconds: 560),
        ),
      ],
      footer: [
        TadabrButton(label: l.onbTaskRead, onPressed: () => finish(true)),
        const SizedBox(height: 4),
        TadabrButton(
          label: l.onbTaskLater,
          kind: TadabrButtonKind.text,
          textColor: c.muted,
          onPressed: () => finish(false),
        ),
      ],
    );
  }
}

class _AudioPill extends StatelessWidget {
  const _AudioPill({required this.reciter, required this.onPlay});
  final String reciter;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: reciter,
            child: InkResponse(
              onTap: onPlay,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/onboarding/play.svg',
                  width: 16,
                  height: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reciter, style: t.text.labelM.copyWith(color: c.ink)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: 0,
                    minHeight: 4,
                    color: c.accent,
                    backgroundColor: c.line,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('0:00', style: t.text.caption.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}

/// 07 Reminders. "Allow notifications" saves the choice and asks the phone;
/// the reminders become the general times (goals/reminders.dart).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final a = ref.watch(onboardingProvider);
    final n = ref.read(onboardingProvider.notifier);
    void finish(bool wanted) {
      n.update((a) => a.copyWith(remindersWanted: wanted));
      n.next();
      // The phone's own prompt, while the next screen comes in.
      if (wanted) {
        ref
            .read(reminderNotificationsProvider)
            .request()
            .then(
              (_) => ref.read(notificationsEnabledProvider.notifier).refresh(),
            );
      }
    }

    return OnboardingPage(
      spacing: 18,
      title: l.onbRemindTitle,
      content: [
        SegmentedControl<ReminderMode>(
          segments: [
            (value: ReminderMode.afterPrayers, label: l.onbRemindModePrayers),
            (value: ReminderMode.customTimes, label: l.onbRemindModeCustom),
          ],
          selected: a.reminderMode,
          onChanged: (m) => n.update((a) => a.copyWith(reminderMode: m)),
        ),
        // Extra room so the switch above and the nudge below sit apart.
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: easeOutStrong,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: easeOutStrong,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: a.reminderMode == ReminderMode.afterPrayers
                  ? _PrayerChoice(
                      key: const ValueKey('prayers'),
                      selected: a.reminderPrayers,
                      onToggle: (p) => n.update((a) {
                        final set = {...a.reminderPrayers};
                        set.contains(p) ? set.remove(p) : set.add(p);
                        return a.copyWith(reminderPrayers: set);
                      }),
                    )
                  : _CustomTimes(
                      key: const ValueKey('times'),
                      times: a.customTimes,
                      onChanged: (times) =>
                          n.update((a) => a.copyWith(customTimes: times)),
                    ),
            ),
          ),
        ),
        OnboardingCard(
          padding: const EdgeInsets.all(4),
          child: ToggleRow(
            title: l.onbRemindNudge,
            subtitle: l.onbRemindNudgeSub,
            value: a.nudgeLater,
            onChanged: (v) => n.update((a) => a.copyWith(nudgeLater: v)),
          ),
        ),
      ],
      footer: [
        TadabrButton(
          label: l.onbRemindAllow,
          onPressed: a.hasReminders ? () => finish(true) : null,
        ),
        const SizedBox(height: 4),
        TadabrButton(
          label: l.onbNotNow,
          kind: TadabrButtonKind.text,
          textColor: c.muted,
          onPressed: () => finish(false),
        ),
      ],
    );
  }
}

/// 08 Grow together. Circles need a backend; for now the choice (and a typed
/// code) is only recorded.
class TogetherScreen extends ConsumerStatefulWidget {
  const TogetherScreen({super.key});

  @override
  ConsumerState<TogetherScreen> createState() => _TogetherScreenState();
}

class _TogetherScreenState extends ConsumerState<TogetherScreen> {
  static const codeLength = 6;
  late final code = TextEditingController(
    text: ref.read(onboardingProvider).joinCode,
  );
  final focus = FocusNode();

  @override
  void dispose() {
    code.dispose();
    focus.dispose();
    super.dispose();
  }

  void _finish(CircleIntent intent) {
    final n = ref.read(onboardingProvider.notifier);
    n.update(
      (a) => a.copyWith(
        circleIntent: intent,
        joinCode: intent == CircleIntent.join ? code.text : '',
      ),
    );
    n.next();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final complete = code.text.length == codeLength;
    return OnboardingPage(
      spacing: 18,
      title: l.onbTogetherTitle,
      largeTitle: true,
      centreTitle: true,
      content: [
        InkWell(
          borderRadius: BorderRadius.circular(t.radius.card),
          onTap: () => _finish(CircleIntent.start),
          child: OnboardingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/onboarding/avatars.svg',
                  width: 114,
                  height: 36,
                ),
                const SizedBox(height: 10),
                Text(
                  l.onbCircleStart,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  l.onbCircleStartSub,
                  style: t.text.bodyM.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ),
        OnboardingCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.onbCircleJoin,
                style: t.text.labelL.copyWith(color: c.ink),
              ),
              const SizedBox(height: 10),
              Stack(
                children: [
                  // The real input: invisible, drives the boxes below.
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: code,
                        focusNode: focus,
                        maxLength: codeLength,
                        textCapitalization: TextCapitalization.characters,
                        autocorrect: false,
                        enableSuggestions: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp('[A-Za-z0-9]'),
                          ),
                          TextInputFormatter.withFunction(
                            (o, v) => v.copyWith(text: v.text.toUpperCase()),
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: l.onbCircleJoin,
                          counterText: '',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: focus.requestFocus,
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          for (var i = 0; i < codeLength; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 52,
                                constraints: const BoxConstraints(maxWidth: 44),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: i < code.text.length
                                      ? Border.all(color: c.accent, width: 1.5)
                                      : Border.all(color: c.line),
                                ),
                                child: Text(
                                  i < code.text.length ? code.text[i] : '',
                                  style: t.text.displayM.copyWith(color: c.ink),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(
          l.onbCirclePrivacy,
          style: t.text.caption.copyWith(color: c.muted),
        ),
      ],
      footer: [
        complete
            ? TadabrButton(
                label: l.onbCircleJoinButton,
                onPressed: () => _finish(CircleIntent.join),
              )
            : TadabrButton(
                label: l.onbCircleStart,
                onPressed: () => _finish(CircleIntent.start),
              ),
        const SizedBox(height: 4),
        TadabrButton(
          label: l.onbMaybeLater,
          kind: TadabrButtonKind.text,
          textColor: c.muted,
          onPressed: () => _finish(CircleIntent.later),
        ),
      ],
    );
  }
}

/// The five prayers as chips; reminders follow each day's prayer times.
class _PrayerChoice extends StatelessWidget {
  const _PrayerChoice({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<Prayer> selected;
  final ValueChanged<Prayer> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    String name(Prayer p) => switch (p) {
      Prayer.fajr => l.onbPrayerFajr,
      Prayer.dhuhr => l.onbPrayerDhuhr,
      Prayer.asr => l.onbPrayerAsr,
      Prayer.maghrib => l.onbPrayerMaghrib,
      Prayer.isha => l.onbPrayerIsha,
    };
    Widget chip(Prayer p) => _Chip(
      label: name(p),
      color: prayerColor(p),
      selected: selected.contains(p),
      onTap: () => onToggle(p),
    );
    // Two rows (Fajr Dhuhr Asr / Maghrib Isha), equal-width chips, no card.
    const gap = 12.0;
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - 2 * gap) / 3;
        Widget sized(Prayer p) => SizedBox(width: w, child: chip(p));
        return Column(
          spacing: gap,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.onbRemindSelectPrompt,
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                sized(Prayer.fajr),
                sized(Prayer.dhuhr),
                sized(Prayer.asr),
              ],
            ),
            Row(
              spacing: gap,
              children: [sized(Prayer.maghrib), sized(Prayer.isha)],
            ),
          ],
        );
      },
    );
  }
}

/// A prayer chip: accent pill when on, outlined when off.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Semantics(
      button: true,
      selected: selected,
      child: PressScale(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: easeOutStrong,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? color : c.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected
                    // A faint light edge keeps dark chips visible on the dark theme.
                    ? (t.brightness == Brightness.dark
                          ? const Color(0x29FFFFFF)
                          : color)
                    : c.line,
              ),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: t.text.labelM.copyWith(
                color: selected ? const Color(0xFFFFFFFF) : c.ink,
              ),
              // Unselected chips keep a small dot of their prayer's colour.
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: selected ? 0 : 8,
                    height: 8,
                    margin: EdgeInsets.only(right: selected ? 0 : 6),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

/// Times the person picks, each removable, with "Add a time" (up to 5).
class _CustomTimes extends StatelessWidget {
  const _CustomTimes({super.key, required this.times, required this.onChanged});

  static const max = 5;
  final List<int> times;
  final ValueChanged<List<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final ml = MaterialLocalizations.of(context);
    String label(int m) => ml.formatTimeOfDay(
      TimeOfDay(hour: m ~/ 60, minute: m % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    Future<void> pick({int? replace}) async {
      final start =
          replace ?? (times.isEmpty ? 20 * 60 : (times.last + 60) % (24 * 60));
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      );
      if (picked == null) return;
      final m = picked.hour * 60 + picked.minute;
      final next = [...times];
      if (replace != null) next.remove(replace);
      if (!next.contains(m)) next.add(m);
      next.sort();
      onChanged(next);
    }

    return OnboardingCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in times)
            InkWell(
              onTap: () => pick(replace: m),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label(m),
                        style: t.text.displayM.copyWith(color: c.ink),
                      ),
                    ),
                    IconButton(
                      tooltip: l.onbRemindRemoveTime(label(m)),
                      onPressed: () => onChanged([...times]..remove(m)),
                      icon: Icon(Icons.close_rounded, color: c.muted, size: 20),
                    ),
                  ],
                ),
              ),
            ).enter(
              context,
              dy: 8,
              duration: const Duration(milliseconds: 300),
            ),
          if (times.length < max)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: TextButton.icon(
                onPressed: pick,
                icon: Icon(Icons.add_rounded, color: c.accent),
                label: Text(
                  l.onbRemindAddTime,
                  style: t.text.labelL.copyWith(color: c.accent),
                ),
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              ),
            ),
          if (times.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.onbRemindPickOne,
                style: t.text.caption.copyWith(color: c.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Two colours, alternating in prayer order: Fajr amber, Dhuhr purple, Asr
/// amber, Maghrib purple, Isha amber. White text passes WCAG AA on both.
Color prayerColor(Prayer p) =>
    p.index.isEven ? const Color(0xFF9A6408) : const Color(0xFF4B3FA8);
