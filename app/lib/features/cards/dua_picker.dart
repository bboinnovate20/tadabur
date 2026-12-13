import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../components/segmented_control.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../hadith/daily_duas.dart';
import '../quran/quran_sheet.dart';
import '../search/quran_search.dart' show normaliseArabic;
import '../search/search_screen.dart' show SearchIcon;
import 'cards.dart';

/// Picks a dua for a card: from hadith or from Hisn al-Muslim (the same
/// switch as the Duas tab), with a search over the Arabic and the English.
Future<CardItemDraft?> pickDua(BuildContext context, {bool daily = false}) =>
    showQuranSheet<CardItemDraft>(
      context: context,
      title: AppLocalizations.of(context).cardPickDua,
      builder: (context) => _DuaPicker(daily: daily),
    );

/// A daily dua or a hadith dua as a card item.
CardItemDraft duaItem(String kind, String ref) => (
  kind: kind,
  ref: ref,
  ayahFrom: null,
  ayahTo: null,
  title: '',
  body: '',
  repeat: 1,
);

/// Whether [query] (already folded) is in any of [texts].
bool _matches(String query, Iterable<String?> texts) =>
    query.isEmpty ||
    texts.any(
      (t) => t != null && normaliseArabic(t).toLowerCase().contains(query),
    );

class _DuaPicker extends ConsumerStatefulWidget {
  const _DuaPicker({required this.daily});
  final bool daily;

  @override
  ConsumerState<_DuaPicker> createState() => _DuaPickerState();
}

class _DuaPickerState extends ConsumerState<_DuaPicker> {
  late var _daily = widget.daily || !hadithDuasReviewed;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final q = normaliseArabic(_query.trim()).toLowerCase();
    final List<Widget> rows;
    if (_daily) {
      final all =
          ref.watch(dailyPickListProvider).value ??
          const <DailyPickListResult>[];
      rows = [
        for (final d in all)
          if (_matches(q, [d.own, d.translation, d.occasion]))
            _Item(
              over: d.occasion,
              arabic: DailyArabic(n: d.n, maxLines: 3, fontSize: 20),
              translation: d.translation,
              onTap: () => Navigator.of(context).pop(duaItem('daily', d.n)),
            ),
      ];
    } else {
      final all =
          ref.watch(duaPickListProvider).value ?? const <DuaPickListResult>[];
      rows = [
        for (final d in all)
          if (_matches(q, [d.arabic, d.translation]))
            _Item(
              arabic: Text(
                d.arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.text.arabicM.copyWith(
                  color: c.ink,
                  fontSize: 20,
                  height: 1.8,
                ),
              ),
              translation: d.translation,
              onTap: () => Navigator.of(context).pop(duaItem('dua', d.duaId)),
            ),
      ];
    }
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              spacing: 10,
              children: [
                if (hadithDuasReviewed)
                  SegmentedControl<bool>(
                    segments: [
                      (value: false, label: l.duasFromHadith),
                      (value: true, label: l.duasDaily),
                    ],
                    selected: _daily,
                    onChanged: (v) => setState(() => _daily = v),
                  ),
                // The app's search pill: its icon, a stadium with the accent
                // edge.
                Material(
                  color: ScreenTint.card(context),
                  shape: StadiumBorder(
                    side: BorderSide(color: c.accent, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      spacing: 12,
                      children: [
                        SearchIcon(color: c.muted, size: 20),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            textInputAction: TextInputAction.search,
                            style: t.text.bodyL.copyWith(color: c.ink),
                            decoration:
                                InputDecoration.collapsed(
                                  hintText: l.cardSearchDuas,
                                  hintStyle: t.text.bodyL.copyWith(
                                    color: c.muted,
                                  ),
                                ).copyWith(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: Text(
                      l.cardNoDuas,
                      style: t.text.bodyM.copyWith(color: c.muted),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      MediaQuery.viewPaddingOf(context).bottom + 20,
                    ),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => rows[i],
                  ),
          ),
        ],
      ),
    );
  }
}

/// One dua to pick: its occasion and an add button on top, the Arabic, then
/// the translation. A tap anywhere adds it.
class _Item extends StatelessWidget {
  const _Item({
    this.over,
    required this.arabic,
    required this.translation,
    required this.onTap,
  });
  final String? over;
  final Widget arabic;
  final String? translation;
  final VoidCallback onTap;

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
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
          decoration: ScreenTint.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      over ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.labelM.copyWith(color: c.muted),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l.cardAddTo,
                    excludeSemantics: true,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c.accentsoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add_rounded, size: 20, color: c.accent),
                    ),
                  ),
                ],
              ),
              arabic,
              if (translation case final tr? when tr.isNotEmpty)
                Text(
                  tr,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: t.text.bodyM.copyWith(color: c.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
