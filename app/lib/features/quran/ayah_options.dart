import 'dart:ui' show ImageFilter;

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/motion.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../audio/quran_player.dart' show quranPlayerProvider;
import '../audio/repeat_sheet.dart';
import '../cards/card_screens.dart' show quranCardItem, showAddToCard;
import '../cards/cards.dart' show CardItemDraft;
import '../share/share_cards.dart';
import 'bookmark_note.dart';
import 'reader_screen.dart' show AyahBody;
import 'reading_settings.dart';

/// Options for one ayah (a tap in the reader) (Figma 20b): the page blurs and dims, the
/// ayah lifts into a card, quick actions above it and a menu below.
Future<void> showAyahOptions(
  BuildContext context, {
  required SurahData surah,
  required AyatOfSurahResult row,
  required ReaderPalette palette,
}) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.transparent,
  transitionDuration: const Duration(milliseconds: 380),
  pageBuilder: (_, animation, _) => _AyahOptions(
    surah: surah,
    row: row,
    palette: palette,
    animation: animation,
  ),
  transitionBuilder: _backdrop,
);

/// The page behind the options blurs and dims; tapping it closes them.
Widget _backdrop(
  BuildContext context,
  Animation<double> a,
  Animation<double> _,
  Widget child,
) {
  final curved = CurvedAnimation(parent: a, curve: easeOutStrong);
  return Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: AnimatedBuilder(
            animation: curved,
            builder: (_, _) => BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 8 * curved.value,
                sigmaY: 8 * curved.value,
              ),
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.28 * curved.value),
              ),
            ),
          ),
        ),
      ),
      // The parts animate in themselves, one after another.
      child,
    ],
  );
}

/// The quoted ayah's Arabic size in the options (font size is in settings).
const _quoteSize = 26.0;

final _bookmarkedProvider = StreamProvider.family<bool, int>((ref, ayahId) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.bookmarks)
        ..where((b) => b.kind.equals('ayah') & b.ayahId.equals(ayahId)))
      .watch()
      .map((rows) => rows.isNotEmpty);
});

class _AyahOptions extends ConsumerWidget {
  const _AyahOptions({
    required this.surah,
    required this.row,
    required this.palette,
    required this.animation,
  });

  final SurahData surah;
  final AyatOfSurahResult row;
  final ReaderPalette palette;

  /// The dialog's open/close progress, for the staggered entrance.
  final Animation<double> animation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final l = AppLocalizations.of(context);
    final settings = ref.watch(readingSettingsProvider);
    final saved = ref.watch(_bookmarkedProvider(row.a.ayahId)).value ?? false;
    final ribbonHere = ref.watch(ribbonProvider).value?.ayahId == row.a.ayahId;
    final a = row.a;
    final ref2 = '${surah.nameTranslit} ${a.surah}:${a.ayah}';
    final text = [
      a.textUthmani,
      if (row.translation != null) row.translation!,
      ref2,
    ].join('\n\n');
    void close() => Navigator.of(context).pop();

    return _OptionsShell(
      palette: p,
      animation: animation,
      actions: [
        // Plays in the mini player; the full player opens from there.
        _action(context, p, Icons.play_arrow_rounded, l.readerPlay, () {
          close();
          ref
              .read(quranPlayerProvider.notifier)
              .playFrom(a.surah, a.ayah, waqfAllowed: true);
        }),
        _action(
          context,
          p,
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          saved ? l.readerSaved : l.readerSave,
          () => toggleBookmarkWithNote(
            context,
            ref,
            () => toggleAyahBookmark(ref.read(userDbProvider), a.ayahId),
          ),
          on: saved,
        ),
        _action(context, p, Icons.menu_book_outlined, l.readerTafsir, () {
          final router = GoRouter.of(context);
          close();
          router.push('/quran/${a.surah}/${a.ayah}/tafsir');
        }),
        _action(context, p, Icons.edit_note_rounded, l.readerReflect, () {
          final router = GoRouter.of(context);
          close();
          router.push('/quran/${a.surah}/${a.ayah}/tafsir?focus=reflection');
        }),
        _action(context, p, Icons.ios_share_rounded, l.readerShare, () async {
          // The options close first: the card opens from the navigator.
          final nav = Navigator.of(context);
          close();
          // The surah's ayat, for the one before and the one after.
          final ayat = await ref
              .read(surahAyatProvider(a.surah).future)
              .catchError((Object _) => const <AyatOfSurahResult>[]);
          ShareAyah? near(int ayah) {
            for (final r in ayat) {
              if (r.a.ayah == ayah) {
                return (
                  ayahId: r.a.ayahId,
                  ayah: r.a.ayah,
                  arabic: r.a.textUthmani,
                  translation: r.translation,
                );
              }
            }
            return null;
          }

          final before = near(a.ayah - 1), after = near(a.ayah + 1);
          final ShareAyah self = (
            ayahId: a.ayahId,
            ayah: a.ayah,
            arabic: a.textUthmani,
            translation: row.translation,
          );
          List<ShareAyah> picked(ShareChoice c) => [
            if (c.before && before != null) before,
            self,
            if (c.after && after != null) after,
          ];
          String reference(ShareChoice c) {
            final r = picked(c);
            return r.length == 1
                ? ref2
                : '${surah.nameTranslit} ${a.surah}:${r.first.ayah}–${r.last.ayah}';
          }

          if (!nav.mounted) return;
          await showAyahShareCard(
            nav.context,
            hasBefore: before != null,
            hasAfter: after != null,
            text: (c) => [
              for (final x in picked(c)) x.arabic,
              for (final x in picked(c)) ?x.translation,
              reference(c),
            ].join('\n\n'),
            cards: [
              for (final bg in ayahBackgrounds)
                (c) => AyahShareCard(
                  reference: reference(c),
                  ayahId: a.ayahId,
                  ayah: a.ayah,
                  arabic: a.textUthmani,
                  translation: row.translation,
                  before: [if (c.before && before != null) before],
                  after: [if (c.after && after != null) after],
                  background: bg,
                ),
            ],
          );
        }),
        _action(
          context,
          p,
          Icons.copy_rounded,
          l.readerCopy,
          () => _copy(context, text),
        ),
      ],
      // The quoted ayah: Arabic only, a fixed size and at most two lines,
      // whatever the reader's settings.
      quote: AyahBody(
        row: row,
        palette: p,
        settings: settings.copyWith(
          showTranslation: false,
          transliteration: false,
          arabicSize: _quoteSize,
        ),
        maxArabicLines: 2,
        bismillah: false,
      ),
      menu: [
        _menuRow(context, p, Icons.repeat_rounded, l.repeatTitle, () {
          final host = Navigator.of(context, rootNavigator: true).context;
          close();
          showRepeatSheet(
            host,
            surah: a.surah,
            ayah: a.ayah,
            waqfAllowed: true,
          );
        }),
        _menuRow(
          context,
          p,
          Icons.bookmark_border_rounded,
          ribbonHere ? l.ribbonRemove : l.ribbonPlace,
          () {
            HapticFeedback.lightImpact();
            final db = ref.read(userDbProvider);
            ribbonHere ? removeRibbon(db) : placeRibbon(db, ayahId: a.ayahId);
            close();
          },
          iconWidget: AppIcon.ribbon(
            on: ribbonHere,
            color: ribbonHere ? p.gold : p.ink,
          ),
        ),
        _menuRow(context, p, Icons.style_outlined, l.cardAddTo, () {
          final host = Navigator.of(context, rootNavigator: true).context;
          close();
          showAddToCard(host, item: quranCardItem(a.ayahId, a.ayahId));
        }),
        _menuRow(
          context,
          p,
          Icons.content_copy_rounded,
          l.readerCopyText,
          () => _copy(context, text),
        ),
      ],
    );
  }
}

/// Options for a hadith or a dua, on a tap: the same as an ayah's, without
/// what only the Quran has (play, tafsir, reflect). [cardItem]: it can go on
/// a dua card; [quote] shows in place of the plain [arabic].
Future<void> showTextOptions(
  BuildContext context, {
  required String arabic,
  required String translation,
  required String reference,
  required String saveKind,
  required String saveRef,
  CardItemDraft? cardItem,
  Widget? quote,
  (String, String)? open,
}) {
  // In the app's colours, not the reader's.
  final palette = ReaderPalette.app(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, animation, _) => _TextOptions(
      arabic: arabic,
      translation: translation,
      reference: reference,
      saveKind: saveKind,
      saveRef: saveRef,
      cardItem: cardItem,
      quote: quote,
      open: open,
      palette: palette,
      animation: animation,
    ),
    transitionBuilder: _backdrop,
  );
}

class _TextOptions extends ConsumerWidget {
  const _TextOptions({
    required this.arabic,
    required this.translation,
    required this.reference,
    required this.saveKind,
    required this.saveRef,
    required this.cardItem,
    required this.quote,
    required this.open,
    required this.palette,
    required this.animation,
  });
  final String arabic, translation, reference, saveKind, saveRef;

  /// A menu row that opens where it is from: (label, route).
  final (String, String)? open;
  final CardItemDraft? cardItem;
  final Widget? quote;
  final ReaderPalette palette;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final p = palette;
    final l = AppLocalizations.of(context);
    final saved =
        ref.watch(itemBookmarkedProvider((saveKind, saveRef))).value ?? false;
    final text = [
      arabic,
      if (translation.isNotEmpty) translation,
      reference,
    ].join('\n\n');
    void close() => Navigator.of(context).pop();
    return _OptionsShell(
      palette: p,
      animation: animation,
      actions: [
        _action(
          context,
          p,
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          saved ? l.readerSaved : l.readerSave,
          () => toggleBookmarkWithNote(
            context,
            ref,
            () =>
                toggleItemBookmark(ref.read(userDbProvider), saveKind, saveRef),
          ),
          on: saved,
        ),
        _action(context, p, Icons.ios_share_rounded, l.readerShare, () {
          // The options close first: the card opens from the navigator.
          final nav = Navigator.of(context);
          close();
          showShareCard(
            nav.context,
            text: text,
            card: (name) => TextShareCard(
              label: saveKind == 'hadith'
                  ? l.shareLabelHadith
                  : l.shareLabelDua,
              arabic: arabic,
              english: translation,
              reference: reference,
              name: name,
            ),
            more: [
              for (final bg in textBackgrounds.skip(1))
                (name) => TextShareCard(
                  label: saveKind == 'hadith'
                      ? l.shareLabelHadith
                      : l.shareLabelDua,
                  arabic: arabic,
                  english: translation,
                  reference: reference,
                  name: name,
                  background: bg,
                ),
            ],
          );
        }),
        _action(
          context,
          p,
          Icons.copy_rounded,
          l.readerCopy,
          () => _copy(context, text),
        ),
      ],
      // The quoted text: Arabic, at most three lines, and where it is from.
      quote: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          quote ??
              Text(
                arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.text.arabicM.copyWith(color: p.ink, height: 1.8),
              ),
          Text(reference, style: t.text.caption.copyWith(color: p.muted)),
        ],
      ),
      menu: [
        if (open case (final label, final route))
          _menuRow(context, p, Icons.menu_book_outlined, label, () {
            final router = GoRouter.of(context);
            close();
            router.push(route);
          }),
        if (cardItem case final item?)
          _menuRow(context, p, Icons.style_outlined, l.cardAddTo, () {
            final host = Navigator.of(context, rootNavigator: true).context;
            close();
            showAddToCard(host, item: item);
          }),
        _menuRow(
          context,
          p,
          Icons.content_copy_rounded,
          l.readerCopyText,
          () => _copy(context, text),
        ),
      ],
    );
  }
}

Future<void> _copy(BuildContext context, String text) async {
  final l = AppLocalizations.of(context);
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  Navigator.of(context).pop();
  messenger?.showSnackBar(
    SnackBar(
      content: Text(l.readerCopied),
      duration: const Duration(seconds: 2),
    ),
  );
}

Widget _action(
  BuildContext context,
  ReaderPalette p,
  IconData icon,
  String label,
  VoidCallback onTap, {
  bool on = false,
}) {
  final t = context.tokens;
  return Expanded(
    child: Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            spacing: 4,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: on ? p.accent : p.accentsoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: on ? p.onaccent : p.accent),
              ),
              Text(label, style: t.text.caption.copyWith(color: p.ink)),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _menuRow(
  BuildContext context,
  ReaderPalette p,
  IconData icon,
  String label,
  VoidCallback onTap, {
  Widget? iconWidget,
}) {
  final t = context.tokens;
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 14, 10),
      child: Row(
        spacing: 14,
        children: [
          iconWidget ?? Icon(icon, size: 22, color: p.ink),
          Expanded(
            child: Text(label, style: t.text.bodyL.copyWith(color: p.ink)),
          ),
        ],
      ),
    ),
  );
}

/// The options' layout: quick actions above, the quoted text in a card, a
/// menu below, and a close button; empty space around them closes too.
class _OptionsShell extends StatelessWidget {
  const _OptionsShell({
    required this.palette,
    required this.animation,
    required this.actions,
    required this.quote,
    required this.menu,
  });
  final ReaderPalette palette;
  final Animation<double> animation;
  final List<Widget> actions, menu;
  final Widget quote;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final l = AppLocalizations.of(context);
    void close() => Navigator.of(context).pop();
    final card = BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 30,
          offset: Offset(0, 12),
          spreadRadius: -8,
        ),
      ],
    );
    // Close (Figma `icon/close-icon`) top right; tapping outside still closes.
    final closeButton = FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0.3, 1, curve: Curves.easeOut),
      ),
      child: Semantics(
        button: true,
        label: l.audioClose,
        excludeSemantics: true,
        child: PressScale(
          child: Material(
            color: p.surface,
            shape: CircleBorder(side: BorderSide(color: p.line)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: close,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/close.svg',
                    width: 14,
                    height: 14,
                    colorFilter: ColorFilter.mode(p.ink, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Stack(
          children: [
            // Empty space around the panels closes too (the scroll area would
            // otherwise swallow those taps); taps on a panel stay on it.
            Center(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: close,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: _staggered(context, animation, [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: card.copyWith(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(children: actions),
                      ),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: card,
                        child: quote,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: 290,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: card.copyWith(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: menu,
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
            Positioned(top: 8, right: 16, child: closeButton),
          ],
        ),
      ),
    );
  }
}

/// The options' entrance: the ayah card lifts in first (scaling up), the quick
/// actions drop in from above and the menu rises from below, each a beat
/// later. Closing plays it in reverse. With reduced motion, a plain fade.
List<Widget> _staggered(
  BuildContext context,
  Animation<double> a,
  List<Widget> parts,
) {
  final still = MediaQuery.disableAnimationsOf(context);
  // (start, end, from offset, from scale) for actions, card, menu.
  const timing = [
    (0.12, 0.8, Offset(0, -0.35), 1.0),
    (0.0, 0.72, Offset(0, 0.04), 0.92),
    (0.22, 0.95, Offset(0, 0.25), 1.0),
  ];
  return [
    for (var (i, part) in parts.indexed)
      Builder(
        builder: (_) {
          final (start, end, from, scale) = timing[i.clamp(0, 2)];
          // A tap on a panel's own background stays on it.
          part = GestureDetector(onTap: () {}, child: part);
          final c = CurvedAnimation(
            parent: a,
            curve: Interval(start, end, curve: Curves.easeOutCubic),
            reverseCurve: const Interval(0, 0.6, curve: Curves.easeInCubic),
          );
          if (still) return FadeTransition(opacity: c, child: part);
          return FadeTransition(
            opacity: c,
            child: SlideTransition(
              position: Tween(begin: from, end: Offset.zero).animate(c),
              child: ScaleTransition(
                scale: Tween(begin: scale, end: 1.0).animate(c),
                child: part,
              ),
            ),
          );
        },
      ),
  ];
}
