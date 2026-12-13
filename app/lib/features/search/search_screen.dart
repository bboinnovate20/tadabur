import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/platform/app_surface.dart';
import '../../components/screen_tint.dart';
import '../../data/packs/pack_manifest.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../quran/bookmark_note.dart';
import '../quran/quran_display.dart';
import '../quran/widgets/quran_widgets.dart';
import '../scan/recitation.dart' show quranLabKey;
import '../scan/scan_screen.dart' show ScanView;
import 'quran_search.dart';

/// The "ask the Quran" search icon (Figma `Icon/ai-search`).
class AiSearchIcon extends StatelessWidget {
  const AiSearchIcon({super.key, required this.color, this.size = 24});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/ai_search.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// The plain search icon: words in the Quran or the hadith, on the phone.
class SearchIcon extends StatelessWidget {
  const SearchIcon({super.key, required this.color, this.size = 24});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/search.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// Hero tag shared by the Quran tab's search pill and this screen's field.
const searchHeroTag = 'quran-search';

/// The pill above the tab bar on the Quran tab. Tap to search.
class QuranSearchPill extends StatelessWidget {
  const QuranSearchPill({super.key});

  @override
  Widget build(BuildContext context) => SearchPill(
    hint: AppLocalizations.of(context).searchHint,
    route: '/quran/search',
    heroTag: searchHeroTag,
    mic: true,
  );
}

/// A search pill above the tab bar: Quran search on the Quran tab, hadith
/// search on the Hadith tab, Ask (the books, through Qaf) on Home.
class SearchPill extends StatelessWidget {
  const SearchPill({
    super.key,
    required this.hint,
    required this.route,
    required this.heroTag,
    this.mic = false,
    this.ai = false,
  });

  final String hint, route;
  final Object heroTag;

  /// Ask (the books, through Qaf): the AI search icon; else the plain one.
  final bool ai;

  /// Scan: record a clip and find the ayat quoted in it.
  final bool mic;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final light = t.brightness == Brightness.light;
    final glass = glassEnabled(context);
    final fg = glass ? c.ink : c.onhero;
    final content = Material(
      type: MaterialType.transparency,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push(route);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: mic ? 16 : 20,
          ),
          child: Row(
            spacing: 12,
            children: [
              ai ? AiSearchIcon(color: fg) : SearchIcon(color: fg),
              Expanded(
                child: Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.text.bodyM.copyWith(
                    color: fg.withValues(alpha: 0.85),
                  ),
                ),
              ),
              // Scan needs Quran Lab's key in the build (quranlab.json).
              if (mic && quranLabKey.isNotEmpty)
                IconButton(
                  tooltip: l.scanTitle,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.mic_none_rounded, color: fg),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    context.push('/quran/search?scan=1');
                  },
                ),
            ],
          ),
        ),
      ),
    );
    return Hero(
      tag: heroTag,
      child: PressScale(
        child: AppSurface(
          radius: 28,
          fallback: (child) => Material(
            color: light ? c.ink : const Color(0xFF453D86),
            shape: StadiumBorder(
              side: BorderSide(
                color: Colors.white.withValues(alpha: light ? 0 : 0.16),
              ),
            ),
            elevation: 6,
            shadowColor: c.hero1.withValues(alpha: 0.4),
            child: child,
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Quran search (Figma 19, 19b, 19c): recent searches and suggestions; a
/// typed reference jumps to the ayah; words find ayat by keyword in the Arabic
/// or in Saheeh International, with the matched words highlighted.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.scan = false});

  /// Opened from the mic: start recording a recitation in place of typing.
  final bool scan;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _field = TextEditingController();
  Timer? _debounce;
  String _query = '';

  /// Recording a recitation in place of the search bar (✕ goes back).
  late var _scanning = widget.scan && quranLabKey.isNotEmpty;

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _set(String q, {bool now = false}) {
    _debounce?.cancel();
    if (now) {
      setState(() => _query = q.trim());
    } else {
      _debounce = Timer(
        const Duration(milliseconds: 250),
        () => mounted ? setState(() => _query = q.trim()) : null,
      );
    }
  }

  void _use(String q) {
    _field.text = q;
    _field.selection = TextSelection.collapsed(offset: q.length);
    _set(q, now: true);
    ref.read(recentSearchesProvider.notifier).add(q);
  }

  void _open(int surah, int ayah) {
    ref.read(recentSearchesProvider.notifier).add(_field.text);
    context.push('/quran/$surah/$ayah');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.viewPaddingOf(context);
    // While reciting, the search bar stays where it is; the recording sits
    // under it (closed with the pill's ✕).
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, pad.top + 8, 16, 8),
            child: Hero(
              tag: searchHeroTag,
              child: Material(
                color: ScreenTint.card(context),
                shape: StadiumBorder(
                  side: BorderSide(color: c.accent, width: 1.5),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      icon: Icon(Icons.arrow_back_rounded, color: c.ink),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _field,
                        enabled: !_scanning,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onChanged: _set,
                        onSubmitted: (q) {
                          _set(q, now: true);
                          ref.read(recentSearchesProvider.notifier).add(q);
                        },
                        style: t.text.bodyL.copyWith(color: c.ink),
                        decoration: InputDecoration.collapsed(
                          hintText: l.searchHint,
                          hintStyle: t.text.bodyL.copyWith(color: c.muted),
                        ),
                      ),
                    ),
                    if (_query.isEmpty && quranLabKey.isNotEmpty && !_scanning)
                      IconButton(
                        tooltip: l.scanTitle,
                        icon: Icon(Icons.mic_none_rounded, color: c.muted),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          FocusScope.of(context).unfocus();
                          setState(() => _scanning = true);
                        },
                      ),
                    if (_query.isNotEmpty)
                      IconButton(
                        tooltip: l.searchClear,
                        icon: Icon(Icons.close_rounded, color: c.muted),
                        onPressed: () {
                          _field.clear();
                          _set('', now: true);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _scanning
                ? ScanView(
                    inline: true,
                    onClose: () => setState(() => _scanning = false),
                  )
                : PackGate(
                    packId: PackManifest.quranId,
                    ready: (_) => _query.isEmpty
                        ? _Start(onUse: _use)
                        : _Results(
                            key: ValueKey(_query),
                            query: _query,
                            onOpen: _open,
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Before typing: recent searches (removable) and suggestions.
class _Start extends ConsumerWidget {
  const _Start({required this.onUse});
  final ValueChanged<String> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final recent = ref.watch(recentSearchesProvider);
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(s, style: t.text.labelM.copyWith(color: c.ink)),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (recent.isNotEmpty) ...[
          heading(l.searchRecent),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in recent)
                InputChip(
                  avatar: Icon(
                    Icons.history_rounded,
                    size: 16,
                    color: c.accent,
                  ),
                  label: Text(q),
                  labelStyle: t.text.labelM.copyWith(color: c.accent),
                  backgroundColor: c.accentsoft,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  onPressed: () => onUse(q),
                  deleteIcon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: c.accent,
                  ),
                  deleteButtonTooltipMessage: l.searchRemove(q),
                  onDeleted: () =>
                      ref.read(recentSearchesProvider.notifier).remove(q),
                ),
            ],
          ),
        ],
        heading(l.searchTry),
        for (final q in [
          l.searchTryPatience,
          l.searchTryRef,
          l.searchTryParents,
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SearchIcon(color: c.muted, size: 20),
            title: Text(q, style: t.text.bodyM.copyWith(color: c.ink)),
            trailing: Icon(Icons.north_west_rounded, size: 18, color: c.muted),
            onTap: () => onUse(q),
          ),
      ],
    );
  }
}

class _Results extends ConsumerStatefulWidget {
  const _Results({super.key, required this.query, required this.onOpen});
  final String query;
  final void Function(int surah, int ayah) onOpen;

  @override
  ConsumerState<_Results> createState() => _ResultsState();
}

/// Words found in the Quran (its Arabic or its translation) and references,
/// on the phone only: the books (Qaf) are asked from Ask on Home.
class _ResultsState extends ConsumerState<_Results> {
  @override
  Widget build(BuildContext context) {
    final query = widget.query;
    final onOpen = widget.onOpen;
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
    final index = ref.watch(quranSearchIndexProvider);
    final reference = surahs.isEmpty ? null : parseReference(query, surahs);
    if (index.value == null) {
      return const _Shimmer();
    }
    final hits = index.value!.search(query);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        MediaQuery.viewPaddingOf(context).bottom + 24,
      ),
      children: [
        if (reference != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: c.accent,
              borderRadius: BorderRadius.circular(t.radius.card),
              child: InkWell(
                borderRadius: BorderRadius.circular(t.radius.card),
                onTap: () => onOpen(reference.surah, reference.ayah ?? 1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(Icons.near_me_rounded, color: c.onaccent),
                      Expanded(
                        child: Text(
                          reference.ayah == null
                              ? l.searchOpenSurah(
                                  surahs[reference.surah - 1].nameTranslit,
                                )
                              : l.searchGoTo(
                                  '${surahs[reference.surah - 1].nameTranslit} '
                                  '${reference.surah}:${reference.ayah}',
                                ),
                          style: t.text.labelL.copyWith(color: c.onaccent),
                        ),
                      ),
                      Icon(Icons.arrow_forward_rounded, color: c.onaccent),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (hits.isEmpty && reference == null)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                l.searchNone,
                style: t.text.bodyM.copyWith(color: c.muted),
              ),
            ),
          ),
        if (hits.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              l.searchCount(hits.length),
              style: t.text.caption.copyWith(color: c.muted),
            ),
          ),
        for (final (i, h) in hits.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ResultCard(
              hit: h,
              surahName: surahs.isEmpty
                  ? ''
                  : surahs[h.ayah.surah - 1].nameTranslit,
              onOpen: () => onOpen(h.ayah.surah, h.ayah.ayah),
            ).enter(context, delay: Duration(milliseconds: 25 * i.clamp(0, 8))),
          ),
      ],
    );
  }
}

class _ResultCard extends ConsumerWidget {
  const _ResultCard({
    required this.hit,
    required this.surahName,
    required this.onOpen,
  });
  final SearchHit hit;
  final String surahName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final display = ref.watch(quranDisplayProvider);
    final c = t.color;
    final l = AppLocalizations.of(context);
    final a = hit.ayah;
    final text = a.translation ?? '';
    final spans = <TextSpan>[];
    var at = 0;
    for (final (s, e) in hit.highlights) {
      if (s < at) continue;
      spans
        ..add(TextSpan(text: text.substring(at, s)))
        ..add(
          TextSpan(
            text: text.substring(s, e),
            style: TextStyle(color: c.accent, fontWeight: FontWeight.w600),
          ),
        );
      at = e;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: ScreenTint.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.goldsoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$surahName ${a.surah}:${a.ayah}',
                  style: t.text.labelM.copyWith(
                    color: c.goldink,
                    fontFeatures: tabular,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: l.readerSave,
                icon: Icon(Icons.bookmark_border_rounded, color: c.muted),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  toggleBookmarkWithNote(
                    context,
                    ref,
                    () =>
                        toggleAyahBookmark(ref.read(userDbProvider), a.ayahId),
                  );
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              display.text(a.ayahId, a.textUthmani),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: display.style(t.text.arabicM).copyWith(color: c.ink),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text.rich(
              TextSpan(children: spans),
              style: t.text.bodyM.copyWith(color: c.ink),
            ),
          ),
          Text(
            l.searchTranslation,
            style: t.text.caption.copyWith(color: c.muted),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onOpen,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(l.searchReadInContext),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder cards while the index is built (first search only).
class _Shimmer extends StatelessWidget {
  const _Shimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            height: 120,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: ScreenTint.cardDecoration(context),
          ),
      ],
    );
  }
}
