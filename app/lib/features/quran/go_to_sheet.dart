import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/platform/app_loading.dart';
import '../../components/segmented_control.dart';
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import 'quran_sheet.dart';
import 'widgets/quran_widgets.dart';

enum _GoBy { surahAyah, page, juz }

/// Go to (Figma 29): pick a surah and ayah, a page or a juz; shows where that
/// is (page and juz) before going.
Future<void> showGoToSheet(BuildContext context) => showQuranSheet<void>(
  reader: true,
  context: context,
  title: AppLocalizations.of(context).goToTitle,
  action: AppLocalizations.of(context).goToCancel,
  builder: (_) => const _GoToSheet(),
);

/// The last start in [starts] at or before ayah [id] (1-based index), i.e.
/// the page or juz that [id] is in. [starts] is in mushaf order.
int _containing(List<AyahData> starts, int id) {
  var lo = 0, hi = starts.length - 1;
  while (lo < hi) {
    final mid = (lo + hi + 1) ~/ 2;
    if (starts[mid].ayahId <= id) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo + 1;
}

class _GoToSheet extends ConsumerStatefulWidget {
  const _GoToSheet();

  @override
  ConsumerState<_GoToSheet> createState() => _GoToSheetState();
}

class _GoToSheetState extends ConsumerState<_GoToSheet> {
  var _by = _GoBy.surahAyah;
  var _surah = 1, _ayah = 1, _page = 1, _juz = 1;
  final _surahWheel = FixedExtentScrollController();
  final _ayahWheel = FixedExtentScrollController();
  final _pageWheel = FixedExtentScrollController();
  final _juzWheel = FixedExtentScrollController();

  @override
  void dispose() {
    for (final c in [_surahWheel, _ayahWheel, _pageWheel, _juzWheel]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
    final pages = ref.watch(pageStartsProvider).value ?? const <AyahData>[];
    final juzs = ref.watch(juzStartsProvider).value ?? const <AyahData>[];
    if (surahs.isEmpty || pages.isEmpty || juzs.isEmpty) {
      return const SizedBox(height: 320, child: Center(child: AppLoading()));
    }
    final ayahCount = surahs[_surah - 1].ayahCount;
    // The target as (surah, ayah).
    final (int, int) target = switch (_by) {
      _GoBy.surahAyah => (_surah, _ayah.clamp(1, ayahCount)),
      _GoBy.page => (pages[_page - 1].surah, pages[_page - 1].ayah),
      _GoBy.juz => (juzs[_juz - 1].surah, juzs[_juz - 1].ayah),
    };
    // Page and juz are worked out here from data already loaded, so the
    // line below never waits (and the sheet never changes height).
    var id = target.$2;
    for (var i = 0; i < target.$1 - 1; i++) {
      id += surahs[i].ayahCount;
    }
    final page = _containing(pages, id), juz = _containing(juzs, id);
    final label =
        '${surahs[target.$1 - 1].nameTranslit} ${target.$1}:${target.$2}';

    Widget wheel({
      required int count,
      required int selected,
      required String Function(int) text,
      required ValueChanged<int> onChanged,
      required FixedExtentScrollController controller,
    }) => Container(
      height: 220,
      decoration: BoxDecoration(
        color: c.accentsoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 40,
        diameterRatio: 1.6,
        physics: const FixedExtentScrollPhysics(),
        overAndUnderCenterOpacity: 0.45,
        onSelectedItemChanged: (i) {
          HapticFeedback.selectionClick();
          onChanged(i + 1);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: count,
          builder: (_, i) => Center(
            child: Text(
              text(i + 1),
              style: (i + 1 == selected ? t.text.labelL : t.text.bodyM)
                  .copyWith(color: c.ink, fontFeatures: tabular),
            ),
          ),
        ),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          SegmentedControl<_GoBy>(
            segments: [
              (value: _GoBy.surahAyah, label: l.goToSurahAyah),
              (value: _GoBy.page, label: l.quranPages),
              (value: _GoBy.juz, label: l.quranJuz),
            ],
            selected: _by,
            onChanged: (v) => setState(() => _by = v),
          ),
          switch (_by) {
            _GoBy.surahAyah => Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: wheel(
                    controller: _surahWheel,
                    count: 114,
                    selected: _surah,
                    text: (n) => '$n · ${surahs[n - 1].nameTranslit}',
                    onChanged: (n) {
                      setState(() => _surah = n);
                      if (_ayahWheel.hasClients) _ayahWheel.jumpToItem(0);
                      _ayah = 1;
                    },
                  ),
                ),
                Expanded(
                  child: wheel(
                    controller: _ayahWheel,
                    count: ayahCount,
                    selected: _ayah,
                    text: (n) => '$n',
                    onChanged: (n) => setState(() => _ayah = n),
                  ),
                ),
              ],
            ),
            _GoBy.page => wheel(
              controller: _pageWheel,
              count: pages.length,
              selected: _page,
              text: (n) => l.quranPageN(n),
              onChanged: (n) => setState(() => _page = n),
            ),
            _GoBy.juz => wheel(
              controller: _juzWheel,
              count: juzs.length,
              selected: _juz,
              text: (n) => l.quranJuzN(n),
              onChanged: (n) => setState(() => _juz = n),
            ),
          },
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.accentsoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l.goToInfo(label, page, juz),
              style: t.text.labelM.copyWith(
                color: c.accent,
                fontFeatures: tabular,
              ),
            ),
          ),
          SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(shape: const StadiumBorder()),
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push('/quran/${target.$1}/${target.$2}');
              },
              child: Text(l.goToButton(label)),
            ),
          ),
        ],
      ),
    );
  }
}
