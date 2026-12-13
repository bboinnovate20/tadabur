import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../goals/goals.dart';
import '../hadith/daily_duas.dart';
import '../home/home_state.dart';
import '../quran/quran_sheet.dart';
import '../quran/quran_text.dart';
import 'card_links.dart' show cardLinksEnabledProvider;
import 'card_send.dart';
import 'cards.dart';
import 'dua_picker.dart';
import 'routine.dart';

/// Dua cards (Figma 24–27). A card holds ayat, duas (from hadith or Hisn
/// al-Muslim) and the person's own words; its routine says which days.

/// The ayat of a Quran item, with the translation, in order.
final itemAyatProvider =
    FutureProvider.family<List<AyatOfSurahResult>, (int, int)>((
      ref,
      range,
    ) async {
      final first = await ref.watch(ayahByIdProvider(range.$1).future);
      if (first == null) return const [];
      final ayat = await ref.watch(surahAyatProvider(first.surah).future);
      return [
        for (final a in ayat)
          if (a.a.ayahId >= range.$1 && a.a.ayahId <= range.$2) a,
      ];
    });

/// "Al-Baqarah 2:255" or "Al-Kahf 18:1–10".
String _quranRef(List<SurahData> surahs, List<AyatOfSurahResult> ayat) {
  if (ayat.isEmpty) return '';
  final a = ayat.first.a, b = ayat.last.a;
  final name = surahs.length >= a.surah ? surahs[a.surah - 1].nameTranslit : '';
  return a.ayah == b.ayah
      ? '$name ${a.surah}:${a.ayah}'
      : '$name ${a.surah}:${a.ayah}–${b.ayah}';
}

Widget _label(BuildContext context, String text, {bool own = false}) {
  final t = context.tokens;
  final c = t.color;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: own ? c.goldsoft : c.accentsoft,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text.toUpperCase(),
      style: t.text.overline.copyWith(color: own ? c.goldink : c.accent),
    ),
  );
}

/// One item as a card: its kind, title, text and how many times.
class CardItemView extends ConsumerWidget {
  const CardItemView({super.key, required this.item, this.full = false});
  final CardItemDraft item;

  /// The doing screen shows the whole text and the translation.
  final bool full;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final arabicStyle = (full ? t.text.arabicL : t.text.arabicM).copyWith(
      color: c.ink,
    );
    final String label, title;
    final Widget? arabic;
    String? translation, credit;
    var gold = false;
    switch (item.kind) {
      case 'own':
        label = l.cardOwnWords;
        title = item.title;
        arabic = null;
        gold = true;
      case 'daily':
        label = l.cardDailyKind;
        title =
            ref.watch(dailyOccasionOfProvider(item.ref)).value?.nameEn ?? '';
        arabic = DailyArabic(
          n: item.ref,
          maxLines: full ? null : 3,
          fontSize: arabicStyle.fontSize ?? 23,
        );
        translation = ref.watch(dailyDuaProvider(item.ref)).value?.translation;
        credit = l.dailyCredit;
      case 'dua':
        label = l.cardDuaKind;
        title = '';
        arabic = Text(
          ref.watch(duaProvider(item.ref)).value?.arabic ?? '',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          maxLines: full ? null : 3,
          overflow: full ? null : TextOverflow.ellipsis,
          style: arabicStyle,
        );
        translation = ref
            .watch(dailyLinksProvider)
            .value?[item.ref]
            ?.translation;
        if (translation != null) credit = l.dailyCredit;
      default:
        final ayat =
            ref.watch(itemAyatProvider((item.ayahFrom!, item.ayahTo!))).value ??
            const <AyatOfSurahResult>[];
        final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
        label = l.cardQuran;
        title = _quranRef(surahs, ayat);
        arabic = Text(
          [for (final a in ayat) quranForDisplay(a.a.textUthmani)].join(' '),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          maxLines: full ? null : 3,
          overflow: full ? null : TextOverflow.ellipsis,
          style: arabicStyle,
        );
        translation = [for (final a in ayat) a.translation ?? ''].join(' ');
        credit = l.searchTranslation;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            _label(context, label, own: gold),
            const Spacer(),
            if (item.repeat > 1 || !full)
              Text(
                '×${item.repeat}',
                style: t.text.labelM.copyWith(color: c.muted),
              ),
          ],
        ),
        if (title.isNotEmpty)
          Text(title, style: t.text.labelL.copyWith(color: c.ink)),
        if (item.kind == 'own')
          Text(item.body, style: t.text.bodyM.copyWith(color: c.ink))
        else ...[
          ?arabic,
          if (full && translation != null && translation.isNotEmpty) ...[
            Text(translation, style: t.text.bodyM.copyWith(color: c.muted)),
            if (credit != null)
              Text(credit, style: t.text.caption.copyWith(color: c.muted)),
          ],
        ],
        if (item.kind == 'own' && !full)
          Text(
            l.cardOwnWordsNote,
            style: t.text.caption.copyWith(color: c.muted),
          ),
      ],
    );
  }
}

/// Every card; "New dua card" is pinned at the bottom.
class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final cards = ref.watch(cardsProvider).value ?? const [];
    final counts = ref.watch(cardItemCountsProvider).value ?? const {};
    final goals = ref.watch(goalsProvider).value ?? const {};
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(
          l.cardsTitle,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final card = cards[i];
          final g = goals[cardGoalKey(card.id)];
          return _Row(
            title: card.name,
            sub: [
              l.cardItems(counts[card.id] ?? 0),
              if (g != null) routineLabel(l, g.weekdays),
            ].join(' · '),
            onTap: () => context.push('/cards/${card.id}'),
          );
        },
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          TadabrButton(
            label: l.cardNew,
            kind: TadabrButtonKind.gold,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/cards/new'),
          ),
          if (ref.watch(cardLinksEnabledProvider))
            TadabrButton(
              label: l.cardAddWithCode,
              kind: TadabrButtonKind.text,
              onPressed: () => showAddWithCode(context),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, this.sub, required this.onTap, this.icon});
  final String title;
  final String? sub;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: ScreenTint.cardDecoration(context),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(title, style: t.text.labelL.copyWith(color: c.ink)),
                    if (sub != null)
                      Text(sub!, style: t.text.bodyM.copyWith(color: c.muted)),
                  ],
                ),
              ),
              Icon(icon ?? Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card (Figma 24): its items and its routine; Start is pinned at the bottom.
class CardScreen extends ConsumerWidget {
  const CardScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final card = ref.watch(cardProvider(id)).value;
    final items = ref.watch(cardItemsProvider(id)).value ?? const [];
    final goal = (ref.watch(goalsProvider).value ?? const {})[cardGoalKey(id)];
    final db = ref.read(userDbProvider);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        actions: [
          if (ref.watch(cardLinksEnabledProvider) && items.isNotEmpty)
            IconButton(
              tooltip: l.cardSend,
              icon: Icon(Icons.ios_share_rounded, color: c.ink),
              onPressed: () => sendDuaCard(context, ref, id),
            ),
          IconButton(
            tooltip: l.cardEdit,
            icon: AppIcon.pen(color: c.ink),
            onPressed: () => context.push('/cards/$id/edit'),
          ),
          IconButton(
            tooltip: l.cardDelete,
            icon: AppIcon.bin(color: c.ink),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l.cardDeleteConfirm(card?.name ?? '')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l.scanCancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l.cardDelete),
                    ),
                  ],
                ),
              );
              if (ok != true) return;
              await deleteCard(db, id);
              if (context.mounted) context.pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(card?.name ?? '', style: t.text.displayL.copyWith(color: c.ink)),
          const SizedBox(height: 4),
          Text(
            [
              l.cardItems(items.length),
              if (card?.fromName case final from?) l.cardFrom(from),
            ].join(' · '),
            style: t.text.bodyM.copyWith(color: c.muted),
          ),
          const SizedBox(height: 16),
          _Row(
            title: goal == null ? l.routineAdd : l.routineTitle,
            sub: goal == null ? null : routineLabel(l, goal.weekdays),
            icon: goal == null
                ? Icons.add_rounded
                : Icons.edit_calendar_rounded,
            onTap: () => showRoutineSheet(context, id),
          ),
          if (goal != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.push('/goals/${cardGoalKey(id)}'),
                child: Text(l.cardGoalWhen),
              ),
            ),
          const SizedBox(height: 16),
          for (final i in items) ...[
            DecoratedBox(
              decoration: ScreenTint.cardDecoration(context),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CardItemView(item: draftOf(i)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          TadabrButton(
            label: l.cardStart,
            kind: TadabrButtonKind.gold,
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed: items.isEmpty
                ? null
                : () => context.push('/cards/$id/do'),
          ),
        ],
      ),
    );
  }
}

/// Make or change a card (Figma 26, without the "when"). Save is pinned at
/// the bottom.
class CardEditScreen extends ConsumerStatefulWidget {
  const CardEditScreen({super.key, this.id, this.first});
  final int? id;

  /// An item to start a new card with (from "Add to dua card").
  final CardItemDraft? first;

  @override
  ConsumerState<CardEditScreen> createState() => _CardEditScreenState();
}

class _CardEditScreenState extends ConsumerState<CardEditScreen> {
  final _name = TextEditingController();
  var _items = <CardItemDraft>[];
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.first case final f?) _items = [f];
    if (widget.id == null) _loaded = true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add(CardItemDraft? item) {
    if (item != null) setState(() => _items = [..._items, item]);
  }

  Future<void> _addQuran() async {
    final range = await pickAyahRange(context, ref);
    if (range == null) return;
    _add((
      kind: 'quran',
      ref: '',
      ayahFrom: range.$1,
      ayahTo: range.$2,
      title: '',
      body: '',
      repeat: 1,
    ));
  }

  Future<void> _addOwn() async {
    final l = AppLocalizations.of(context);
    final title = TextEditingController(), body = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.cardOwnWords),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            TextField(
              controller: title,
              decoration: InputDecoration(labelText: l.cardOwnTitle),
            ),
            TextField(
              controller: body,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(labelText: l.cardOwnText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.scanCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.cardAdd),
          ),
        ],
      ),
    );
    if (ok == true && body.text.trim().isNotEmpty) {
      _add((
        kind: 'own',
        ref: '',
        ayahFrom: null,
        ayahTo: null,
        title: title.text.trim(),
        body: body.text.trim(),
        repeat: 1,
      ));
    }
    title.dispose();
    body.dispose();
  }

  Future<void> _save() async {
    unawaited(HapticFeedback.mediumImpact());
    final l = AppLocalizations.of(context);
    final name = _name.text.trim().isEmpty ? l.cardUntitled : _name.text.trim();
    final id = await saveCard(
      ref.read(userDbProvider),
      id: widget.id,
      name: name,
      items: _items,
    );
    if (!mounted) return;
    widget.id == null ? context.pushReplacement('/cards/$id') : context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    if (!_loaded) {
      final card = ref.watch(cardProvider(widget.id!));
      final items = ref.watch(cardItemsProvider(widget.id!));
      if (card.hasValue && items.hasValue) {
        _loaded = true;
        _name.text = card.value?.name ?? '';
        _items = [for (final i in items.value!) draftOf(i)];
      }
    }
    Widget source(String title, IconData icon, VoidCallback onTap) => Expanded(
      child: _Row(title: title, icon: icon, onTap: onTap),
    );
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: Icon(Icons.close_rounded, color: c.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.id == null ? l.cardNew : l.cardEdit,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.cardName),
          ),
          const SizedBox(height: 20),
          Text(
            l.cardItemsTitle,
            style: t.text.overline.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) => setState(() {
              final list = [..._items];
              list.insert(to, list.removeAt(from));
              _items = list;
            }),
            children: [
              for (final (n, item) in _items.indexed)
                Padding(
                  key: ObjectKey(item),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: DecoratedBox(
                    decoration: ScreenTint.cardDecoration(context),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 8, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ReorderableDragStartListener(
                            index: n,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.drag_indicator_rounded,
                                color: c.muted,
                              ),
                            ),
                          ),
                          Expanded(child: CardItemView(item: item)),
                          Column(
                            children: [
                              IconButton(
                                tooltip: l.cardRemoveItem,
                                icon: AppIcon.bin(color: c.muted),
                                onPressed: () => setState(
                                  () => _items = [..._items]..removeAt(n),
                                ),
                              ),
                              IconButton(
                                tooltip: l.cardRepeat,
                                icon: Icon(
                                  Icons.repeat_rounded,
                                  color: c.muted,
                                ),
                                onPressed: () => setState(() {
                                  final list = [..._items];
                                  final i = list[n];
                                  list[n] = (
                                    kind: i.kind,
                                    ref: i.ref,
                                    ayahFrom: i.ayahFrom,
                                    ayahTo: i.ayahTo,
                                    title: i.title,
                                    body: i.body,
                                    repeat: i.repeat >= 10 ? 1 : i.repeat + 1,
                                  );
                                  _items = list;
                                }),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l.cardAddFrom, style: t.text.overline.copyWith(color: c.muted)),
          const SizedBox(height: 8),
          Row(
            spacing: 12,
            children: [
              source(l.cardQuranSource, Icons.menu_book_rounded, _addQuran),
              source(
                l.cardDuaSource,
                Icons.front_hand_outlined,
                () async => _add(await pickDua(context)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              source(
                l.cardDailySource,
                Icons.wb_twilight_rounded,
                () async => _add(await pickDua(context, daily: true)),
              ),
              source(l.cardOwnWords, Icons.edit_outlined, _addOwn),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          TadabrButton(
            label: l.cardSave,
            kind: TadabrButtonKind.gold,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

/// Asks for ayat: a surah, then the first and last ayah. Returns ayah ids.
Future<(int, int)?> pickAyahRange(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final surahs = await ref.read(surahsProvider.future);
  if (!context.mounted) return null;
  final surah = await showQuranSheet<SurahData>(
    context: context,
    title: l.cardPickSurah,
    builder: (context) => ListView.builder(
      itemCount: surahs.length,
      itemBuilder: (context, i) => ListTile(
        leading: Text('${i + 1}'),
        title: Text(surahs[i].nameTranslit),
        onTap: () => Navigator.of(context).pop(surahs[i]),
      ),
    ),
  );
  if (surah == null || !context.mounted) return null;
  final range = await showQuranSheet<(int, int)>(
    context: context,
    title: surah.nameTranslit,
    builder: (context) => _RangePicker(count: surah.ayahCount),
  );
  if (range == null) return null;
  final a = await ref.read(ayahAtProvider((surah.surah, range.$1)).future);
  final b = await ref.read(ayahAtProvider((surah.surah, range.$2)).future);
  if (a == null || b == null) return null;
  return (a.ayahId, b.ayahId);
}

class _RangePicker extends StatefulWidget {
  const _RangePicker({required this.count});
  final int count;

  @override
  State<_RangePicker> createState() => _RangePickerState();
}

class _RangePickerState extends State<_RangePicker> {
  var _from = 1, _to = 1;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    Widget stepper(String label, int value, ValueChanged<int> set) => Row(
      children: [
        Expanded(
          child: Text(label, style: t.text.labelL.copyWith(color: c.ink)),
        ),
        IconButton(
          tooltip: '$label −',
          onPressed: value > 1 ? () => set(value - 1) : null,
          color: c.ink,
          disabledColor: c.muted.withValues(alpha: 0.5),
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: t.text.labelL.copyWith(color: c.accent),
          ),
        ),
        IconButton(
          tooltip: '$label +',
          onPressed: value < widget.count ? () => set(value + 1) : null,
          color: c.ink,
          disabledColor: c.muted.withValues(alpha: 0.5),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          stepper(
            l.cardFromAyah,
            _from,
            (v) => setState(() {
              _from = v;
              if (_to < v) _to = v;
            }),
          ),
          stepper(
            l.cardToAyah,
            _to,
            (v) => setState(() {
              _to = v;
              if (_from > v) _from = v;
            }),
          ),
          const SizedBox(height: 16),
          TadabrButton(
            label: l.cardAdd,
            onPressed: () => Navigator.of(context).pop((_from, _to)),
          ),
        ],
      ),
    );
  }
}

/// Reciting a card (Figma 25): one item a page; swipe or Previous/Next to
/// move. Done on the last item marks the card's routine done for today.
class CardDoScreen extends ConsumerStatefulWidget {
  const CardDoScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<CardDoScreen> createState() => _CardDoScreenState();
}

class _CardDoScreenState extends ConsumerState<CardDoScreen> {
  final _pages = PageController();
  var _index = 0;
  var _finished = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int to) => _pages.animateToPage(
    to,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  Future<void> _done() async {
    unawaited(HapticFeedback.mediumImpact());
    await setCardDone(
      ref.read(userDbProvider),
      widget.id,
      ref.read(clockProvider)(),
      true,
    );
    if (mounted) setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final card = ref.watch(cardProvider(widget.id)).value;
    final items = ref.watch(cardItemsProvider(widget.id)).value ?? const [];
    if (items.isEmpty) {
      return Scaffold(backgroundColor: ScreenTint.bg(context));
    }
    final last = _index >= items.length - 1;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: Icon(Icons.close_rounded, color: c.ink),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(card?.name ?? '', style: t.text.labelL.copyWith(color: c.ink)),
            if (!_finished)
              Text(
                l.cardItemOf(_index + 1, items.length),
                style: t.text.caption.copyWith(color: c.muted),
              ),
          ],
        ),
      ),
      body: _finished
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    Icon(Icons.check_circle_rounded, size: 72, color: c.accent),
                    Text(
                      l.cardComplete,
                      style: t.text.displayM.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    spacing: 6,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 4,
                            decoration: BoxDecoration(
                              color: i <= _index ? c.accent : c.line,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: items.length,
                    onPageChanged: (i) {
                      HapticFeedback.selectionClick();
                      setState(() => _index = i);
                    },
                    itemBuilder: (_, i) => SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: DecoratedBox(
                        decoration: ScreenTint.cardDecoration(context),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: CardItemView(
                            item: draftOf(items[i]),
                            full: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: BottomActionBar(
        children: _finished
            ? [
                TadabrButton(
                  label: l.homeRoutineDone,
                  kind: TadabrButtonKind.gold,
                  onPressed: () => context.pop(),
                ),
              ]
            : [
                TadabrButton(
                  label: l.cardPrevious,
                  kind: TadabrButtonKind.secondary,
                  onPressed: _index == 0 ? null : () => _go(_index - 1),
                ),
                TadabrButton(
                  label: last ? l.homeRoutineDone : l.cardNext,
                  kind: TadabrButtonKind.gold,
                  onPressed: last ? _done : () => _go(_index + 1),
                ),
              ],
      ),
    );
  }
}

/// A card item for a range of ayat.
CardItemDraft quranCardItem(int from, int to) => (
  kind: 'quran',
  ref: '',
  ayahFrom: from,
  ayahTo: to,
  title: '',
  body: '',
  repeat: 1,
);

/// A card item for a dua: `dua` (found in hadith) or `daily` (Hisn al-Muslim).
CardItemDraft duaCardItem(String kind, String ref) => (
  kind: kind,
  ref: ref,
  ayahFrom: null,
  ayahTo: null,
  title: '',
  body: '',
  repeat: 1,
);

/// "Add to dua card" from an ayah or a dua (Figma 27): pick cards, how many
/// times, or start a new card with it.
Future<void> showAddToCard(
  BuildContext context, {
  required CardItemDraft item,
}) => showQuranSheet<void>(
  context: context,
  // From the reader: in its colours; from hadith or duas: the app's.
  reader: item.kind == 'quran',
  title: AppLocalizations.of(context).cardAddTo,
  builder: (context) => _AddToCard(item: item),
);

class _AddToCard extends ConsumerStatefulWidget {
  const _AddToCard({required this.item});
  final CardItemDraft item;

  @override
  ConsumerState<_AddToCard> createState() => _AddToCardState();
}

class _AddToCardState extends ConsumerState<_AddToCard> {
  final _picked = <int>{};
  var _repeat = 1;

  CardItemDraft get _item => (
    kind: widget.item.kind,
    ref: widget.item.ref,
    ayahFrom: widget.item.ayahFrom,
    ayahTo: widget.item.ayahTo,
    title: widget.item.title,
    body: widget.item.body,
    repeat: _repeat,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final cards = ref.watch(cardsProvider).value ?? const [];
    final counts = ref.watch(cardItemCountsProvider).value ?? const {};
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      children: [
        for (final card in cards)
          CheckboxListTile(
            value: _picked.contains(card.id),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(card.name, style: t.text.labelL.copyWith(color: c.ink)),
            subtitle: Text(
              l.cardItems(counts[card.id] ?? 0),
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
            onChanged: (on) => setState(
              () => on == true ? _picked.add(card.id) : _picked.remove(card.id),
            ),
          ),
        ListTile(
          leading: Icon(Icons.add_rounded, color: c.accent),
          title: Text(
            l.cardNewWithAyah,
            style: t.text.labelL.copyWith(color: c.accent),
          ),
          onTap: () {
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            router.push('/cards/new', extra: _item);
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.cardRepeat,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
              ),
              IconButton(
                tooltip: '${l.cardRepeat} −',
                onPressed: _repeat > 1 ? () => setState(() => _repeat--) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Text('×$_repeat', style: t.text.labelL.copyWith(color: c.accent)),
              IconButton(
                tooltip: '${l.cardRepeat} +',
                onPressed: _repeat < 10
                    ? () => setState(() => _repeat++)
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TadabrButton(
            label: l.cardAddToCount(_picked.length),
            onPressed: _picked.isEmpty
                ? null
                : () async {
                    unawaited(HapticFeedback.mediumImpact());
                    await addToCards(ref.read(userDbProvider), _picked, _item);
                    if (context.mounted) Navigator.of(context).pop();
                  },
          ),
        ),
      ],
    );
  }
}
