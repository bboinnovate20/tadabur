import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/hadith/hadith_providers.dart';
import '../../data/quran/quran_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../badges/badges.dart';
import '../home/widgets/prayer_card.dart' show prayerName;
import '../onboarding/onboarding_state.dart' show Prayer;
import '../share/share_cards.dart';
import 'lookback.dart';

/// "Jumada al-Ula 1448", "1447", "2026".
String lookbackName(AppLocalizations l, LookbackPeriod p) =>
    p.kind == LookbackKind.month
    ? '${l.hijriMonth('m${p.month}')} ${p.year}'
    : p.kind == LookbackKind.hijriYear
    ? l.lookbackHijriYear('${p.year}')
    : '${p.year}';

/// "10 November – 9 December 2026".
String lookbackDates(BuildContext context, LookbackPeriod p) {
  final locale = Localizations.localeOf(context).toString();
  final end = DateFormat('d MMMM y', locale);
  final from = p.from.year == p.to.year
      ? DateFormat('d MMMM', locale)
      : DateFormat('d MMMM y', locale);
  return '${from.format(p.from)} – ${end.format(p.to)}';
}

const _cream = Color(0xFFF3ECDB);
const _lilac = Color(0xFFC9C1EC);
const _gold = Color(0xFFE9CE92);

TextStyle _text(double size, Color colour, {bool strong = false}) => TextStyle(
  fontFamily: 'Figtree',
  fontSize: size,
  color: colour,
  fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
  height: 1.3,
);

TextStyle _display(double size, Color colour, {double height = 1.05}) =>
    TextStyle(
      fontFamily: 'DM Serif Display',
      fontSize: size,
      color: colour,
      height: height,
    );

/// What one story says, in the share card's units (1080 wide): the player
/// scales it to the screen and the share card sets it on its own.
class LookbackStoryBody extends ConsumerWidget {
  const LookbackStoryBody({
    super.key,
    required this.period,
    required this.story,
  });
  final LookbackPeriod period;
  final LookbackStory story;

  static const width = 920.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final number = NumberFormat.decimalPattern(locale);
    final n = story.value;
    final top = story.top;

    Widget big(String value, String caption) => _Centered([
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(value, style: _display(360, _gold, height: 0.95)),
      ),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: _text(60, _cream, strong: true),
      ),
    ]);
    Widget named(String caption, String name, [String? sub]) => _Centered([
      Text(
        caption,
        textAlign: TextAlign.center,
        style: _text(52, _lilac, strong: true),
      ),
      Text(name, textAlign: TextAlign.center, style: _display(150, _gold)),
      if (sub != null)
        Text(sub, textAlign: TextAlign.center, style: _text(52, _cream)),
    ]);
    Widget list(String title, List<(String, String)> rows) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 44,
      children: [
        Text(title, style: _display(96, _gold)),
        for (final (i, (name, sub)) in rows.indexed)
          Row(
            spacing: 32,
            children: [
              SizedBox(
                width: 64,
                child: Text('${i + 1}', style: _display(72, _lilac)),
              ),
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _text(54, _cream, strong: true),
                ),
              ),
              Text(sub, style: _text(40, _lilac)),
            ],
          ),
      ],
    );
    Widget totals(String title) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 48,
      children: [
        Text(title, style: _display(96, _cream)),
        for (final (what, count) in top)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number.format(count),
                style: _display(150, _gold, height: 1),
              ),
              Text(switch (what) {
                'pages' => l.lookbackPages(count),
                'minutes' => l.lookbackMinutesShort(count),
                'hadith' => l.lookbackHadithRead(count),
                _ => l.lookbackActive(count),
              }, style: _text(50, _cream, strong: true)),
            ],
          ),
      ],
    );

    final surahs = ref.watch(quranDbProvider) == null
        ? const <SurahData>[]
        : ref.watch(surahsProvider).value ?? const <SurahData>[];
    String surah(String no) =>
        surahs.where((s) => '${s.surah}' == no).firstOrNull?.nameTranslit ?? '';
    String book(String id) =>
        (ref.watch(hadithBooksProvider).value ?? const <BookData>[])
            .where((b) => b.bookId == id)
            .firstOrNull
            ?.nameEn ??
        '';

    final Widget body = switch (story.kind) {
      LookbackStoryKind.title => _Centered([
        Text(
          l.lookbackOne.toUpperCase(),
          style: _text(40, _gold, strong: true).copyWith(letterSpacing: 4.8),
        ),
        Text(
          lookbackName(l, period),
          textAlign: TextAlign.center,
          style: _display(150, _cream),
        ),
        Text(
          lookbackDates(context, period),
          textAlign: TextAlign.center,
          style: _text(44, _lilac),
        ),
      ]),
      LookbackStoryKind.minutes => big(number.format(n), l.lookbackMinutes(n)),
      LookbackStoryKind.pages => big(number.format(n), l.lookbackPages(n)),
      LookbackStoryKind.goalDays => big('$n', l.lookbackGoalDays(n)),
      LookbackStoryKind.goalWeeks => big('$n', l.lookbackGoalWeeks(n)),
      LookbackStoryKind.khatm =>
        n >= mushafPageCount
            ? big('$mushafPageCount', l.lookbackKhatmDone)
            : big('${100 * n ~/ mushafPageCount}%', l.lookbackKhatm),
      LookbackStoryKind.active => big('$n', l.lookbackActive(n)),
      LookbackStoryKind.streak => big('$n', l.lookbackStreak),
      LookbackStoryKind.surahs => list(l.lookbackSurahs, [
        for (final (s, m) in top) (surah(s), l.progressMinutes(m)),
      ]),
      LookbackStoryKind.books => list(l.lookbackBooks, [
        for (final (id, count) in top) (book(id), number.format(count)),
      ]),
      LookbackStoryKind.prayer => named(
        l.lookbackPrayer,
        prayerName(l, Prayer.values.byName(top.first.$1)),
      ),
      LookbackStoryKind.saved => named(
        l.lookbackSaved,
        surah(top.first.$1),
        l.lookbackSavedCount(top.first.$2),
      ),
      LookbackStoryKind.hadith => () {
        final h = ref
            .watch(hadithByIdProvider(int.tryParse(top.first.$1) ?? 0))
            .value;
        return named(
          l.lookbackHadith,
          h == null ? '' : '${book(h.bookId)} ${h.number}',
          l.lookbackHadithDays(top.first.$2),
        );
      }(),
      LookbackStoryKind.badges => _Centered([
        Text(l.lookbackBadges, style: _display(96, _gold)),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 48,
          runSpacing: 48,
          children: [
            for (final (name, _) in top.take(6))
              if (BadgeId.values.asNameMap()[name] case final b?)
                SizedBox(
                  width: 250,
                  child: Column(
                    spacing: 16,
                    children: [
                      Image.asset(b.image(earned: true), width: 220),
                      Text(
                        b.title(l),
                        textAlign: TextAlign.center,
                        style: _text(38, _cream, strong: true),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ]),
      LookbackStoryKind.months => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 64,
        children: [
          Text(l.lookbackMonths, style: _display(96, _gold)),
          _MonthBars(top),
        ],
      ),
      LookbackStoryKind.soFar => totals(
        l.lookbackSoFar(l.lookbackHijriYear('${period.year}')),
      ),
      LookbackStoryKind.summary => totals(lookbackName(l, period)),
    };
    return SizedBox(
      width: width,
      child: Material(type: MaterialType.transparency, child: body),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 40,
    children: children,
  );
}

/// Twelve bars, 1–12, the tallest month full height.
class _MonthBars extends StatelessWidget {
  const _MonthBars(this.months);
  final List<(String, int)> months;

  @override
  Widget build(BuildContext context) {
    final most = months.fold(1, (m, e) => e.$2 > m ? e.$2 : m);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 20,
      children: [
        for (final (name, n) in months)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                if (n == most) Text('$n', style: _text(34, _cream)),
                Container(
                  height: 12 + 480 * n / most,
                  decoration: BoxDecoration(
                    color: n == 0 ? _lilac.withValues(alpha: 0.3) : _gold,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                Text(name, style: _text(34, _lilac)),
              ],
            ),
          ),
      ],
    );
  }
}

/// One story as an image to share (1080 × 1920), as the other cards.
class LookbackShareCard extends StatelessWidget {
  const LookbackShareCard({
    super.key,
    required this.period,
    required this.story,
    required this.name,
  });
  final LookbackPeriod period;
  final LookbackStory story;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final named =
        story.kind == LookbackStoryKind.title ||
        story.kind == LookbackStoryKind.summary;
    return ShareCard(
      background: ShareBackground.night,
      name: name,
      spacing: 72,
      children: [
        LookbackStoryBody(period: period, story: story),
        if (!named)
          Text(lookbackName(l, period), style: _text(44, _lilac, strong: true)),
      ],
    );
  }
}
