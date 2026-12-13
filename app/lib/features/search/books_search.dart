import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/screen_tint.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/hadith/hadith_text.dart';
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../hadith/hadith_detail.dart' show hadithRoute;
import '../home/home_state.dart' show clockProvider;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import '../quran/quran_text.dart';
import 'quran_search.dart' show QuranSearchIndex, quranSearchIndexProvider;

/// Search in the classical books (Qaf), through Tadabr's search server
/// (server/qaf-search): passages quoted exactly as Qaf returns them, from all
/// books and from the hadith collections (two Qaf searches a question). No AI
/// writes anything (user's decisions, 7 and 8 Dec 2026).

/// The search server's address (`--dart-define=TADABR_SEARCH_URL=...`).
/// Empty: book search is off.
const searchServerUrl = String.fromEnvironment('TADABR_SEARCH_URL');

@immutable
class BookPassage {
  const BookPassage({
    this.id = '',
    required this.n,
    required this.text,
    required this.title,
    required this.url,
    required this.turathUrl,
  });

  factory BookPassage.fromJson(Map<String, dynamic> j) => BookPassage(
    id: j['id'] as String? ?? '',
    n: j['n'] as int,
    text: j['text'] as String? ?? '',
    title: j['title'] as String? ?? '',
    url: j['url'] as String? ?? '',
    turathUrl: j['turathUrl'] as String? ?? '',
  );

  final int n;
  final String id, text, title, url, turathUrl;
}

@immutable
class BooksAnswer {
  const BooksAnswer({required this.passages, this.hadith = const []});

  factory BooksAnswer.fromJson(Map<String, dynamic> j) => BooksAnswer(
    passages: [
      for (final p in (j['passages'] as List? ?? const []))
        BookPassage.fromJson(p as Map<String, dynamic>),
    ],
    hadith: [
      for (final p in (j['hadith'] as List? ?? const []))
        BookPassage.fromJson(p as Map<String, dynamic>),
    ],
  );

  /// From all the books (a hadith passage found here too is under [hadith]).
  final List<BookPassage> passages;

  /// From the hadith collections only.
  final List<BookPassage> hadith;
}

class BooksSearchError implements Exception {
  const BooksSearchError({required this.busy, this.limit = false});

  /// The allowance or the rate limit is used up: try later.
  final bool busy;

  /// This phone has asked [askWeeklyLimit] questions in the last 7 days.
  final bool limit;
}

/// Asks the search server. Overridden in tests.
abstract class BooksSearch {
  Future<BooksAnswer> ask(String question);
}

class HttpBooksSearch implements BooksSearch {
  const HttpBooksSearch(this.url);
  final String url;

  @override
  Future<BooksAnswer> ask(String question) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.postUrl(Uri.parse(url));
      req.headers.contentType = ContentType.json;
      final arabic = RegExp('[؀-ۿ]').hasMatch(question);
      req.write(
        jsonEncode({'question': question, 'locale': arabic ? 'ar' : 'en'}),
      );
      final res = await req.close().timeout(const Duration(seconds: 45));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode == 429) throw const BooksSearchError(busy: true);
      if (res.statusCode != 200) throw const BooksSearchError(busy: false);
      return BooksAnswer.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } on SocketException {
      throw const BooksSearchError(busy: false);
    } finally {
      client.close();
    }
  }
}

final booksSearchProvider = Provider<BooksSearch?>(
  (ref) =>
      searchServerUrl.isEmpty ? null : const HttpBooksSearch(searchServerUrl),
);

/// Questions one person can ask the books in 7 days (user, 8 Dec 2026):
/// Qaf's weekly allowance is shared by everyone.
const askWeeklyLimit = 100;

/// When this phone asked the books, in the last 7 days.
class AskAllowance {
  AskAllowance(this._prefs, this._now);
  static const storageKey = 'ask.times';
  final SharedPreferences _prefs;
  final DateTime Function() _now;

  List<DateTime> get _recent {
    final since = _now().subtract(const Duration(days: 7));
    return [
      for (final s in _prefs.getStringList(storageKey) ?? const <String>[])
        if (DateTime.tryParse(s) case final d? when d.isAfter(since)) d,
    ];
  }

  bool get used => _recent.length >= askWeeklyLimit;

  void record() => _prefs.setStringList(storageKey, [
    for (final d in _recent) d.toIso8601String(),
    _now().toIso8601String(),
  ]);
}

final askAllowanceProvider = Provider<AskAllowance>(
  (ref) => AskAllowance(
    ref.watch(sharedPreferencesProvider),
    ref.watch(clockProvider),
  ),
);

final booksAnswerProvider = FutureProvider.autoDispose
    .family<BooksAnswer, String>((ref, question) async {
      final search = ref.watch(booksSearchProvider);
      if (search == null) throw StateError('book search is off');
      final allowance = ref.read(askAllowanceProvider);
      if (allowance.used) {
        throw const BooksSearchError(busy: false, limit: true);
      }
      final answer = await search.ask(question);
      allowance.record();
      return answer;
    });

String booksErrorText(AppLocalizations l, Object error) => switch (error) {
  BooksSearchError(limit: true) => l.askLimitReached(askWeeklyLimit),
  BooksSearchError(busy: true) => l.searchBooksBusy,
  _ => l.searchBooksOffline,
};

/// The passages, with the search's state while it runs.
class BooksPassages extends ConsumerWidget {
  const BooksPassages({super.key, required this.question});
  final String question;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final answer = ref.watch(booksAnswerProvider(question));
    final passages = answer.value?.passages;
    if (passages == null || passages.isEmpty) {
      final text = switch (answer) {
        AsyncLoading() => l.searchBooksLoading,
        AsyncError(:final error) => booksErrorText(l, error),
        _ => l.searchBooksNone,
      };
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            if (answer.isLoading)
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.accent,
                ),
              ),
            Text(text, style: t.text.bodyM.copyWith(color: c.muted)),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
          child: Text(
            l.searchFromBooks.toUpperCase(),
            style: t.text.overline.copyWith(color: c.muted),
          ),
        ),
        for (final p in passages)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PassageCard(passage: p),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l.searchBooksCredit,
            style: t.text.caption.copyWith(color: c.muted),
          ),
        ),
      ],
    );
  }
}

final _quote = RegExp('﴿([^﴾]+)﴾');

/// The Quran quotes (﴿ ﴾) in a book's passage, each matched to its ayah or
/// ayat, in order and once each. A phrase found in several places in the
/// Quran is linked only to an ayah the passage quotes in full; else not.
List<List<SearchCorpusResult>> versesIn(String text, QuranSearchIndex index) {
  final quotes = [for (final m in _quote.allMatches(text)) m[1]!];
  final found = [for (final q in quotes) index.quoteOf(q)];
  final near = {
    for (final f in found)
      for (final a in f) a.ayahId,
  };
  final out = <List<SearchCorpusResult>>[];
  final seen = <int>{};
  for (var i = 0; i < quotes.length; i++) {
    final f = found[i].isNotEmpty
        ? found[i]
        : index.quoteOf(quotes[i], near: near);
    if (f.isNotEmpty && seen.add(f.first.ayahId)) out.add(f);
  }
  return out;
}

class _PassageCard extends ConsumerStatefulWidget {
  const _PassageCard({required this.passage});
  final BookPassage passage;

  @override
  ConsumerState<_PassageCard> createState() => _PassageCardState();
}

class _PassageCardState extends ConsumerState<_PassageCard> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final p = widget.passage;
    final index = ref.watch(quranSearchIndexProvider).value;
    final verses = index == null
        ? const <List<SearchCorpusResult>>[]
        : versesIn(p.text, index);
    final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
    Widget link(String label, String url, IconData icon) => TextButton.icon(
      style: TextButton.styleFrom(padding: const EdgeInsets.only(right: 8)),
      onPressed: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _open = !_open);
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          decoration: ScreenTint.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: c.accentsoft,
                    child: Text(
                      '${p.n}',
                      style: t.text.labelM.copyWith(color: c.accent),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      p.title,
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                  ),
                ],
              ),
              // Quoted exactly as Qaf returns it.
              Text(
                p.text.trim(),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: _open ? null : 6,
                overflow: _open ? null : TextOverflow.ellipsis,
                style: t.text.arabicM.copyWith(
                  color: c.ink,
                  fontSize: 21,
                  height: 1.9,
                ),
              ),
              // The ayat it quotes: the app's translation, opening the reader.
              for (final v in verses)
                _QuotedVerse(
                  ayat: v,
                  surahName: surahs.length >= v.first.surah
                      ? surahs[v.first.surah - 1].nameTranslit
                      : '',
                  open: _open,
                ),
              Wrap(
                children: [
                  if (p.url.isNotEmpty)
                    link(l.searchOnQaf, p.url, Icons.open_in_new_rounded),
                  if (p.turathUrl.isNotEmpty)
                    link(
                      l.searchPrintedPage,
                      p.turathUrl,
                      Icons.menu_book_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuotedVerse extends StatelessWidget {
  const _QuotedVerse({
    required this.ayat,
    required this.surahName,
    required this.open,
  });
  final List<SearchCorpusResult> ayat;
  final String surahName;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final first = ayat.first, last = ayat.last;
    final ref = ayat.length == 1
        ? '${first.surah}:${first.ayah}'
        : '${first.surah}:${first.ayah}–${last.ayah}';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
      decoration: BoxDecoration(
        color: c.accentsoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ayat.map((a) => a.translation ?? '').join(' '),
            maxLines: open ? null : 3,
            overflow: open ? null : TextOverflow.ellipsis,
            style: t.text.bodyM.copyWith(color: c.ink),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () {
              HapticFeedback.selectionClick();
              context.push('/quran/${first.surah}/${first.ayah}');
            },
            icon: const Icon(Icons.menu_book_rounded, size: 16),
            label: Text('$surahName $ref'.trim()),
          ),
        ],
      ),
    );
  }
}

/// The books' answer: the passages.
class BooksAnswerView extends StatelessWidget {
  const BooksAnswerView({super.key, required this.question});
  final String question;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [BooksPassages(question: question)],
    ),
  );
}

/// After the normal results: ask the books (Qaf) with the same words.
class AskAiButton extends StatelessWidget {
  const AskAiButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: OutlinedButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            onPressed();
          },
          icon: const Icon(Icons.menu_book_rounded, size: 18),
          label: Text(l.searchTheBooks),
        ),
      ),
    );
  }
}

/// Ask (from the pill on Home): one question to every source: the closest
/// ayat (opening the reader), the closest hadith (opening their chapter),
/// then Qaf's passages from the books with their links.
class AskScreen extends StatefulWidget {
  const AskScreen({super.key, this.initial = ''});
  final String initial;

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  late final _field = TextEditingController(text: widget.initial);
  late var _question = widget.initial.trim();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        titleSpacing: 0,
        title: Hero(
          tag: askHeroTag,
          child: Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: _field,
              autofocus: _question.isEmpty,
              textInputAction: TextInputAction.search,
              onSubmitted: (q) => setState(() => _question = q.trim()),
              style: t.text.bodyL.copyWith(color: c.ink),
              decoration: InputDecoration.collapsed(
                hintText: l.askHint,
                hintStyle: t.text.bodyL.copyWith(color: c.muted),
              ),
            ),
          ),
        ),
      ),
      body: _question.isEmpty
          ? const SizedBox.shrink()
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                MediaQuery.viewPaddingOf(context).bottom + 24,
              ),
              children: [_AskResults(question: _question)],
            ),
    );
  }
}

const askHeroTag = 'ask-pill';

class _AskResults extends ConsumerWidget {
  const _AskResults({required this.question});
  final String question;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final answer = ref.watch(booksAnswerProvider(question));
    final a = answer.value;
    if (a == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            if (answer.isLoading)
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.accent,
                ),
              ),
            Flexible(
              child: Text(
                answer.hasError
                    ? booksErrorText(l, answer.error!)
                    : l.searchBooksLoading,
                textAlign: TextAlign.center,
                style: t.text.bodyM.copyWith(color: c.muted),
              ),
            ),
          ],
        ),
      );
    }
    // The Quran: the ayat the passages quote, the most quoted first.
    final index = ref.watch(quranSearchIndexProvider).value;
    final counted = <int, (List<SearchCorpusResult>, int)>{};
    if (index != null) {
      for (final p in [...a.hadith, ...a.passages]) {
        for (final v in versesIn(p.text, index)) {
          final k = v.first.ayahId;
          counted[k] = (v, (counted[k]?.$2 ?? 0) + 1);
        }
      }
    }
    final verses = counted.values.toList()
      ..sort((x, y) => y.$2 - x.$2); // stable: first quoted first on ties
    final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Text(
        s.toUpperCase(),
        style: t.text.overline.copyWith(color: c.muted),
      ),
    );
    // What was found, named: "Quran and hadith on “…”".
    final kinds = [
      if (verses.isNotEmpty) l.askKindQuran,
      if (a.hadith.isNotEmpty) l.askKindHadith,
      if (a.passages.isNotEmpty) l.askKindBooks,
    ];
    final named = switch (kinds) {
      [] => null,
      [final k] => k,
      [final x, final y] => l.askAnd(x, y),
      _ => l.askAnd(kinds.sublist(0, kinds.length - 1).join(', '), kinds.last),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Text(
            named == null
                ? l.searchBooksNone
                : l.askFoundOn(
                    named[0].toUpperCase() + named.substring(1),
                    question,
                  ),
            style: t.text.labelL.copyWith(color: c.ink),
          ),
        ),
        if (verses.isNotEmpty) ...[
          heading(l.tabQuran),
          for (final (v, _) in verses.take(5))
            _AskVerse(
              ayat: v,
              surahName: surahs.length >= v.first.surah
                  ? surahs[v.first.surah - 1].nameTranslit
                  : '',
            ),
        ],
        if (a.hadith.isNotEmpty) ...[
          heading(l.tabHadith),
          for (final p in a.hadith)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AskHadith(passage: p),
            ),
        ],
        if (a.passages.isNotEmpty) ...[
          heading(l.searchFromBooks),
          for (final p in a.passages)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PassageCard(passage: p),
            ),
        ],
        if (named != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l.searchBooksCredit,
              style: t.text.caption.copyWith(color: c.muted),
            ),
          ),
      ],
    );
  }
}

/// An ayah (or ayat) the books quote: the pack's text and translation,
/// opening the reader.
class _AskVerse extends StatelessWidget {
  const _AskVerse({required this.ayat, required this.surahName});
  final List<SearchCorpusResult> ayat;
  final String surahName;

  @override
  Widget build(BuildContext context) {
    final first = ayat.first, last = ayat.last;
    final ref = ayat.length == 1
        ? '${first.surah}:${first.ayah}'
        : '${first.surah}:${first.ayah}–${last.ayah}';
    return _AskCard(
      title: '$surahName $ref'.trim(),
      arabic: ayat.map((a) => quranForDisplay(a.textUthmani)).join(' '),
      text: ayat.map((a) => a.translation ?? '').join(' '),
      onTap: () => context.push('/quran/${first.surah}/${first.ayah}'),
    );
  }
}

/// A passage from a hadith collection: the hadith in the app when its Arabic
/// matches one, else the passage as Qaf gave it.
class _AskHadith extends ConsumerWidget {
  const _AskHadith({required this.passage});
  final BookPassage passage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(hadithOfPassageProvider(passage.text)).value;
    if (h == null) return _PassageCard(passage: passage);
    final books = ref.watch(hadithBooksProvider).value ?? const <BookData>[];
    final book = books.where((b) => b.bookId == h.bookId).firstOrNull;
    return _AskCard(
      title: '${book?.nameEn ?? ''} ${h.number}'.trim(),
      arabic: h.arabic,
      text: h.english,
      onTap: () => context.push(hadithRoute(h.hadithId)),
    );
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({
    required this.title,
    required this.text,
    required this.onTap,
    this.arabic,
  });
  final String title, text;
  final String? arabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(t.radius.card),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: ScreenTint.cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Text(title, style: t.text.labelL.copyWith(color: c.accent)),
                if (arabic case final ar?)
                  Text(
                    ar,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.arabicM.copyWith(color: c.ink, height: 1.8),
                  ),
                Text(
                  text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: t.text.bodyM.copyWith(color: c.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
