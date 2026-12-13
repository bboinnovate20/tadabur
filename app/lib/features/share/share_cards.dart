import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart' show onboardingProvider;
import '../quran/quran_ayah_arabic.dart';

// Story-size share cards (1080 × 1920), as designed in Figma ("Share cards"
// page). Laid out in those pixels and scaled to fit; captured at full size.

const shareCardSize = Size(1080, 1920);

const _onhero = Color(0xFFF3F0FF);
const _gold = Color(0xFFE2C06B);
const _goldhi = Color(0xFFF6E2A8);
const _lilac = Color(0xFFA99DFF);
const _ink = Color(0xFF1C1A33);
const _goldink = Color(0xFF6F561A);

/// A card's colour (at the top; it darkens toward the bottom).
enum ShareBackground {
  night(Color(0xFF3B318F)),
  sage(Color(0xFF1F5A4C)),
  paper(Color(0xFFFBF4E6), light: true),

  /// Drawn in Figma (Share background/…), for the ayah card.
  nightSky(Color(0xFF1A2556), art: 'assets/share/bg_night_sky.svg'),
  page(Color(0xFFFBF4E6), art: 'assets/share/bg_page.svg', light: true),

  /// Photos (Figma "Islamic Photos", Wikimedia Commons), with their credit.
  mosqueNight(
    _photoTint,
    photo: 'assets/share/photo_mosque_night.jpg',
    credit: 'Photo: sam garza · CC BY 2.0 · Wikimedia Commons',
  ),
  desertNight(
    _photoTint,
    photo: 'assets/share/photo_desert_night.jpg',
    credit: 'Photo: Jared Evans · CC0 · Wikimedia Commons',
  ),
  domeKuwait(
    _photoTint,
    photo: 'assets/share/photo_dome_kuwait.jpg',
    credit: 'Photo: Zairon · CC BY 4.0 · Wikimedia Commons',
  ),

  /// Photos (Figma "Nature Photos").
  flowersNight(_photoTint, photo: 'assets/share/photo_flowers_night.jpg'),
  flowersSunset(_photoTint, photo: 'assets/share/photo_flowers_sunset.jpg'),
  grassSky(_photoTint, photo: 'assets/share/photo_grass_sky.jpg'),
  cherryBlossom(_photoTint, photo: 'assets/share/photo_cherry_blossom.jpg');

  const ShareBackground(
    this.colour, {
    this.art,
    this.photo,
    this.credit,
    this.light = false,
  });

  /// The colour at the top; it darkens toward the bottom.
  final Color colour;

  /// A full-card drawing in place of the gradient and the big star.
  final String? art;

  /// A full-card photo, under a dark veil so the text reads on it.
  final String? photo;

  /// The photo's credit, shown at the foot of the card (licences ask for it).
  final String? credit;

  /// Dark text on it.
  final bool light;
}

/// The veil over a photo (Figma: #0F0D1F, 62% → 72% → 86%).
const _photoTint = Color(0xFF0F0D1F);

const _photos = [
  ShareBackground.mosqueNight,
  ShareBackground.desertNight,
  ShareBackground.domeKuwait,
  ShareBackground.flowersNight,
  ShareBackground.flowersSunset,
  ShareBackground.grassSky,
  ShareBackground.cherryBlossom,
];

/// The ayah card's backgrounds, swiped through in the preview.
const ayahBackgrounds = [
  ShareBackground.night,
  ShareBackground.nightSky,
  ShareBackground.page,
  ..._photos,
];

/// The hadith and dua card's backgrounds: paper first.
const textBackgrounds = [
  ShareBackground.paper,
  ShareBackground.night,
  ShareBackground.nightSky,
  ..._photos,
];

TextStyle _figtree(
  double size,
  Color color, {
  FontWeight w = FontWeight.w400,
}) => TextStyle(
  fontFamily: 'Figtree',
  fontSize: size,
  color: color,
  fontWeight: w,
  height: 1.3,
);

TextStyle _serif(double size, Color color) => TextStyle(
  fontFamily: 'DM Serif Display',
  fontSize: size,
  color: color,
  // Figures only: no room kept for descenders.
  height: 0.86,
  leadingDistribution: TextLeadingDistribution.even,
);

/// The card's frame: background, the content centred, and the footer (the
/// name, if shown, and the Tadabr mark).
class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.background,
    required this.children,
    this.top,
    this.name,
    this.spacing = 40,
  });

  final ShareBackground background;
  final List<Widget> children;

  /// The illustration, kept close above the first child.
  final Widget? top;

  /// Shown at the bottom; null hides it.
  final String? name;
  final double spacing;

  bool get _light => background.light;

  @override
  Widget build(BuildContext context) {
    final foot = _light ? _ink : _onhero;
    const inset = 80.0;
    // Its own text style, so a capture never inherits the screen's.
    return SizedBox.fromSize(
      size: shareCardSize,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (background.photo case final photo?) ...[
              Image.asset(photo, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      _photoTint.withValues(alpha: 0.62),
                      _photoTint.withValues(alpha: 0.72),
                      _photoTint.withValues(alpha: 0.86),
                    ],
                  ),
                ),
              ),
            ] else if (background.art case final art?)
              SvgPicture.asset(art, fit: BoxFit.cover)
            else ...[
              // The colour at the top, darker toward the bottom.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      background.colour,
                      Color.lerp(
                        background.colour,
                        const Color(0xFF000000),
                        _light ? 0.08 : 0.45,
                      )!,
                    ],
                  ),
                ),
              ),
              // One big eight-pointed star, low on the card.
              Positioned(
                left: 40,
                right: 40,
                top: 1080,
                height: 1000,
                child: CustomPaint(
                  painter: _StarPainter(
                    _light
                        ? _gold.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(inset, 260, inset, 260),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: spacing,
                children: [
                  if (top case final top?)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [top, children.first],
                    )
                  else
                    children.first,
                  ...children.skip(1),
                ],
              ),
            ),
            if (name case final name?)
              Positioned(
                left: inset,
                right: inset,
                top: 110,
                child: Row(
                  spacing: 20,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: _gold,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        name.characters.first.toUpperCase(),
                        style: _figtree(40, _ink, w: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _figtree(44, foot, w: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            Positioned(
              left: inset,
              right: inset,
              bottom: 110,
              height: 96,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/onboarding/logo_tadabr.svg',
                    width: 72,
                    height: 72,
                  ),
                  const SizedBox(width: 16),
                  Text('Tadabr', style: _figtree(40, foot, w: FontWeight.w600)),
                ],
              ),
            ),
            if (background.credit case final credit?)
              Positioned(
                left: inset,
                right: inset,
                bottom: 44,
                child: Text(
                  credit,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _figtree(24, foot.withValues(alpha: 0.6)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// An eight-pointed star (two squares, one turned 45°), filled.
class _StarPainter extends CustomPainter {
  const _StarPainter(this.colour);
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final half = size.shortestSide * 0.35;
    final square = Path()
      ..addRect(
        Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2),
      );
    final star = Path.combine(
      PathOperation.union,
      square,
      square.transform(Matrix4.rotationZ(0.785398).storage),
    );
    canvas
      ..translate(c.dx, c.dy)
      ..drawPath(star, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.colour != colour;
}

/// The Quran on its stand (top of the Quran cards). The drawing has empty
/// space above and below it: that is trimmed so it sits close to the text.
Widget _quran(double size) => SizedBox(
  width: size,
  height: size * 0.72,
  child: OverflowBox(
    maxHeight: size,
    child: SvgPicture.asset(
      'assets/share/quran.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  ),
);

Widget _overline(String s, Color color) => Text(
  s.toUpperCase(),
  textAlign: TextAlign.center,
  style: _figtree(40, color, w: FontWeight.w600).copyWith(letterSpacing: 4.8),
);

Widget _rule(Color color) => Container(
  width: 160,
  height: 4,
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(2),
  ),
);

/// The streak: lantern, the number of days, this week, the best.
class StreakShareCard extends StatelessWidget {
  const StreakShareCard({
    super.key,
    required this.days,
    required this.best,
    required this.week,
    required this.weekLabels,
    this.name,
  });

  final int days, best;

  /// This week, Monday first: active or not (null: still to come).
  final List<bool?> week;
  final List<String> weekLabels;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ShareCard(
      background: ShareBackground.night,
      name: name,
      top: Image.asset(
        'assets/share/lantern_gold.png',
        width: 240,
        height: 240,
      ),
      children: [
        _overline(l.shareRoutine, _lilac),
        Text('$days', style: _serif(380, _goldhi)),
        Text(
          l.shareDaysInARow(days),
          style: _figtree(64, _onhero, w: FontWeight.w600),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 28,
          children: [
            for (var i = 0; i < week.length; i++)
              Column(
                spacing: 14,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: week[i] == true ? _gold : null,
                      border: Border.all(
                        color: _gold.withValues(
                          alpha: week[i] == true ? 1 : 0.5,
                        ),
                        width: 4,
                      ),
                    ),
                  ),
                  Text(
                    weekLabels[i],
                    style: _figtree(
                      34,
                      _onhero.withValues(alpha: 0.7),
                      w: FontWeight.w500,
                    ),
                  ),
                ],
              ),
          ],
        ),
        Text(l.profileBestStreak(best), style: _figtree(44, _lilac)),
      ],
    );
  }
}

/// An earned badge: its artwork, its name, how it was earned, and when.
class BadgeShareCard extends StatelessWidget {
  const BadgeShareCard({
    super.key,
    required this.image,
    required this.title,
    required this.how,
    required this.earned,
    this.name,
  });

  /// The badge's earned artwork (an asset path).
  final String image;
  final String title, how;

  /// "Earned · Dec 10, 2026".
  final String earned;
  final String? name;

  @override
  Widget build(BuildContext context) => ShareCard(
    background: ShareBackground.night,
    name: name,
    top: Image.asset(image, width: 640, height: 640, fit: BoxFit.contain),
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: _serif(150, _goldhi).copyWith(height: 1.1),
      ),
      Text(
        how,
        textAlign: TextAlign.center,
        style: _figtree(60, _onhero, w: FontWeight.w600),
      ),
      Text(earned, style: _figtree(44, _lilac)),
    ],
  );
}

/// A Hijri month or a week: the Quran, pages read, on how many days.
class MonthShareCard extends StatelessWidget {
  const MonthShareCard({
    super.key,
    required this.month,
    this.week = false,
    required this.perDay,
    this.name,
  });

  /// The period, after "in": "Jumada al-Akhirah 1448", or "this week".
  final String month;

  /// The period is a week (no "in").
  final bool week;
  final List<int> perDay;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = perDay.fold(0, (a, b) => a + b);
    final active = perDay.where((p) => p > 0).length;
    return ShareCard(
      background: ShareBackground.night,
      name: name,
      top: _quran(400),
      children: [
        Text('$total', style: _serif(380, _goldhi)),
        Text(
          l.sharePagesRead(total),
          textAlign: TextAlign.center,
          style: _figtree(64, _onhero, w: FontWeight.w600),
        ),
        Text(
          week ? month : l.shareIn(month),
          textAlign: TextAlign.center,
          style: _figtree(48, _lilac, w: FontWeight.w600),
        ),
        Text(l.shareOnDays(active), style: _figtree(44, _lilac)),
      ],
    );
  }
}

/// Totals for a period (all time, or this month): a title, when, and a list
/// of numbers with what they count.
class TotalsShareCard extends StatelessWidget {
  const TotalsShareCard({
    super.key,
    required this.title,
    this.when = const [],
    required this.stats,
    this.name,
  });

  /// "All time since", "This month".
  final String title;

  /// The period: the Hijri month, then the Gregorian one.
  final List<String> when;

  /// (number, what it counts), in order.
  final List<(String, String)> stats;
  final String? name;

  @override
  Widget build(BuildContext context) => ShareCard(
    background: ShareBackground.sage,
    name: name,
    top: _quran(340),
    spacing: 56,
    children: [
      Column(
        spacing: 8,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: _figtree(64, _onhero, w: FontWeight.w600),
          ),
          for (final line in when)
            Text(
              line,
              textAlign: TextAlign.center,
              style: _figtree(48, _goldhi, w: FontWeight.w600),
            ),
        ],
      ),
      SizedBox(
        width: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 44,
          children: [
            for (final (value, label) in stats)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(value, style: _serif(170, _goldhi)),
                  ),
                  Text(label, style: _figtree(52, _onhero, w: FontWeight.w600)),
                ],
              ),
          ],
        ),
      ),
    ],
  );
}

/// An ayah: its reference, the Arabic, the translation.
/// One ayah on a share card. [arabic] is the pack's Uthmani text.
typedef ShareAyah = ({
  int ayahId,
  int ayah,
  String arabic,
  String? translation,
});

class AyahShareCard extends StatelessWidget {
  const AyahShareCard({
    super.key,
    required this.reference,
    required this.ayahId,
    required this.ayah,
    required this.arabic,
    this.translation,
    this.name,
    this.before = const [],
    this.after = const [],
    this.background = ShareBackground.night,
  });

  final String reference;
  final int ayahId, ayah;
  final ShareBackground background;

  /// The pack's Uthmani text: sizes the card, and stands in until the
  /// chosen font's own text is ready ([QuranAyahArabic]).
  final String arabic;
  final String? translation;
  final String? name;

  /// The ayat shared with this one: the one before, the one after.
  final List<ShareAyah> before, after;

  @override
  Widget build(BuildContext context) {
    final ayat = <ShareAyah>[
      ...before,
      (ayahId: ayahId, ayah: ayah, arabic: arabic, translation: translation),
      ...after,
    ];
    final several = ayat.length > 1;
    final arabicLength = ayat.fold(0, (n, a) => n + a.arabic.length);
    final english = [
      for (final a in ayat)
        if (a.translation case final t? when t.isNotEmpty)
          several ? '(${a.ayah}) $t' : t,
    ].join(' ');
    // Long ayat shrink to fit the card.
    final size = arabicLength < 60
        ? 132.0
        : arabicLength < 160
        ? 96.0
        : arabicLength < 320
        ? 72.0
        : 56.0;
    final light = background.light;
    return ShareCard(
      background: background,
      name: name,
      top: _quran(260),
      spacing: 56,
      children: [
        _overline(reference, light ? _goldink : _lilac),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 880,
              child: Column(
                spacing: 56,
                children: [
                  for (final a in ayat)
                    QuranAyahArabic(
                      ayahId: a.ayahId,
                      ayah: a.ayah,
                      uthmani: a.arabic,
                      fontSize: size,
                      color: light ? _ink : _goldhi,
                      height: 1.7,
                    ),
                  if (english.isNotEmpty) ...[
                    _rule(light ? _goldink : _gold.withValues(alpha: 0.7)),
                    Text(
                      english,
                      textAlign: TextAlign.center,
                      style: _figtree(
                        size < 96 ? 42 : 52,
                        light ? _ink : _onhero,
                      ).copyWith(height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A hadith or dua: the Arabic, the English, the reference. On paper
/// first; the other [textBackgrounds] are swiped to in the preview.
class TextShareCard extends StatelessWidget {
  const TextShareCard({
    super.key,
    required this.label,
    required this.arabic,
    required this.english,
    required this.reference,
    this.name,
    this.background = ShareBackground.paper,
  });

  final String label, arabic, english, reference;
  final String? name;
  final ShareBackground background;

  @override
  Widget build(BuildContext context) {
    final long = arabic.length + english.length > 700;
    final light = background.light;
    final ink = light ? _ink : _onhero;
    final accent = light ? _goldink : _gold;
    return ShareCard(
      background: background,
      name: name,
      spacing: 48,
      children: [
        _overline(label, accent),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 840,
              child: Column(
                spacing: 48,
                children: [
                  if (arabic.isNotEmpty)
                    Text(
                      arabic,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: 'Scheherazade New',
                        fontSize: long ? 56 : 72,
                        color: light ? _ink : _goldhi,
                        height: 1.8,
                      ),
                    ),
                  if (arabic.isNotEmpty && english.isNotEmpty)
                    _rule(light ? _gold : _gold.withValues(alpha: 0.7)),
                  if (english.isNotEmpty)
                    Text(
                      english,
                      textAlign: TextAlign.center,
                      style: _figtree(
                        long ? 38 : 44,
                        ink,
                      ).copyWith(height: 1.45),
                    ),
                ],
              ),
            ),
          ),
        ),
        Text(
          reference,
          textAlign: TextAlign.center,
          style: _figtree(36, accent, w: FontWeight.w600),
        ),
      ],
    );
  }
}

/// The event card's backgrounds, swiped through in the preview.
const eventBackgrounds = [
  ShareBackground.night,
  ShareBackground.sage,
  ShareBackground.paper,
];

/// A community event: the date, the kind, the title, when and where, and
/// what it is about. Nothing about the person sharing it.
class EventShareCard extends StatelessWidget {
  const EventShareCard({
    super.key,
    required this.type,
    required this.title,
    required this.weekday,
    required this.day,
    required this.month,
    required this.date,
    required this.when,
    required this.place,
    required this.area,
    this.about = '',
    this.background = ShareBackground.night,
  });

  /// The date tile: "FRI", "21", "NOV".
  final String weekday, day, month;

  /// "Friday 21 November", and "After Maghrib · 6:30 pm".
  final String date, when;
  final String type, title, place, area, about;
  final ShareBackground background;

  @override
  Widget build(BuildContext context) {
    final light = background.light;
    final ink = light ? _ink : _onhero;
    final soft = ink.withValues(alpha: 0.72);
    final accent = light ? _goldink : _gold;

    Widget line(String main, String sub) => Column(
      spacing: 8,
      children: [
        Text(
          main,
          textAlign: TextAlign.center,
          style: _figtree(48, ink, w: FontWeight.w600),
        ),
        Text(sub, textAlign: TextAlign.center, style: _figtree(40, soft)),
      ],
    );

    return ShareCard(
      background: background,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 920,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 44,
                children: [
                  Container(
                    width: 220,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: BoxDecoration(
                      color: light
                          ? _gold.withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Column(
                      spacing: 14,
                      children: [
                        _overline(weekday, accent),
                        Text(day, style: _serif(132, ink)),
                        _overline(month, accent),
                      ],
                    ),
                  ),
                  Column(
                    spacing: 28,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: light
                              ? _gold.withValues(alpha: 0.28)
                              : _goldhi,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          type.toUpperCase(),
                          style: _figtree(
                            32,
                            _goldink,
                            w: FontWeight.w600,
                          ).copyWith(letterSpacing: 3),
                        ),
                      ),
                      Text(
                        // No line break after a hyphen ("Al-Kahf").
                        title.replaceAll('-', '-\u2060'),
                        textAlign: TextAlign.center,
                        style: _serif(104, ink).copyWith(height: 1.08),
                      ),
                    ],
                  ),
                  _rule(light ? _gold : _gold.withValues(alpha: 0.7)),
                  line(date, when),
                  line(place, area),
                  if (about.isNotEmpty)
                    Text(
                      about,
                      textAlign: TextAlign.center,
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                      style: _figtree(40, soft).copyWith(height: 1.45),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the person picked in the share preview: their name (or null), and
/// for an ayah, whether the ayah before and the one after go with it.
typedef ShareChoice = ({String? name, bool before, bool after});

/// Opens a preview of a share card, with a switch for the name, and shares
/// it as a 1080 × 1920 image. [card] builds the card with the name or null;
/// [more] are the same card on other backgrounds, swiped to sideways.
/// [nameSwitch] false: the card never shows the name, so no switch for it.
Future<void> showShareCard(
  BuildContext context, {
  required Widget Function(String? name) card,
  List<Widget Function(String? name)> more = const [],
  String? text,
  bool nameSwitch = true,
}) => _showSheet(
  context,
  cards: [
    for (final b in [card, ...more]) (c) => b(c.name),
  ],
  text: (_) => text,
  nameSwitch: nameSwitch,
);

/// The ayah's share preview: in place of the name, the ayah before and the
/// one after can be added ([hasBefore], [hasAfter]: within the surah).
Future<void> showAyahShareCard(
  BuildContext context, {
  required List<Widget Function(ShareChoice choice)> cards,
  required bool hasBefore,
  required bool hasAfter,
  String? Function(ShareChoice choice)? text,
}) => _showSheet(
  context,
  cards: cards,
  text: text ?? (_) => null,
  verses: (before: hasBefore, after: hasAfter),
);

Future<void> _showSheet(
  BuildContext context, {
  required List<Widget Function(ShareChoice choice)> cards,
  required String? Function(ShareChoice choice) text,
  ({bool before, bool after})? verses,
  bool nameSwitch = true,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: context.tokens.color.bg,
  builder: (_) => _ShareSheet(
    cards: cards,
    text: text,
    verses: verses,
    nameSwitch: nameSwitch,
  ),
);

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({
    required this.cards,
    required this.text,
    this.verses,
    this.nameSwitch = true,
  });
  final List<Widget Function(ShareChoice choice)> cards;
  final String? Function(ShareChoice choice) text;

  /// Ayah cards: which neighbours exist. Null: the name switch instead.
  final ({bool before, bool after})? verses;

  /// False: the card has no name on it, so no switch for it.
  final bool nameSwitch;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  late final _boundaries = [for (final _ in widget.cards) GlobalKey()];
  // The cards beside the current one show at the edges, so it is clear
  // there are more backgrounds: each page is the card plus a small gap.
  var _pages = PageController(viewportFraction: 0.8);

  PageController _controllerFor(double fraction) {
    if ((_pages.viewportFraction - fraction).abs() > 0.01) {
      final old = _pages;
      _pages = PageController(viewportFraction: fraction, initialPage: _page);
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    return _pages;
  }

  var _page = 0;
  var _showName = true;
  var _before = false, _after = false;
  var _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _busy = true);
    try {
      final file = await captureShareCard(_boundaries[_page]);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          sharePositionOrigin: origin,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final verses = widget.verses;
    final name = widget.nameSwitch
        ? ref.watch(onboardingProvider).name.trim()
        : '';
    final ShareChoice choice = (
      name: verses == null && _showName && name.isNotEmpty ? name : null,
      before: _before,
      after: _after,
    );
    final text = widget.text(choice);
    final pad = MediaQuery.viewPaddingOf(context);
    const side = EdgeInsets.symmetric(horizontal: 20);

    Widget chip(String label, bool on, ValueChanged<bool> set) => FilterChip(
      label: Text(label),
      selected: on,
      onSelected: (v) {
        HapticFeedback.selectionClick();
        setState(() => set(v));
      },
    );

    return Padding(
      padding: EdgeInsets.only(top: 16, bottom: pad.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Flexible(
            child: LayoutBuilder(
              builder: (context, box) {
                // As tall as fits, with the card 80% of the width at most.
                final width = math.min(
                  box.maxWidth * 0.8,
                  box.maxHeight * shareCardSize.aspectRatio,
                );
                final pages = _controllerFor(
                  math.min(1, (width + 12) / box.maxWidth),
                );
                return SizedBox(
                  height: width / shareCardSize.aspectRatio,
                  child: PageView.builder(
                    controller: pages,
                    itemCount: widget.cards.length,
                    onPageChanged: (i) {
                      HapticFeedback.selectionClick();
                      setState(() => _page = i);
                    },
                    itemBuilder: (context, i) => AnimatedBuilder(
                      animation: pages,
                      builder: (context, child) {
                        // The cards beside the current one are smaller.
                        final at =
                            _pages.hasClients && _pages.position.haveDimensions
                            ? _pages.page ?? _page.toDouble()
                            : _page.toDouble();
                        final away = (at - i).abs().clamp(0.0, 1.0);
                        return Transform.scale(
                          scale: 1 - 0.1 * away,
                          child: Opacity(opacity: 1 - 0.3 * away, child: child),
                        );
                      },
                      child: Center(
                        child: SizedBox(
                          width: width,
                          child: AspectRatio(
                            aspectRatio: shareCardSize.aspectRatio,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                t.radius.card,
                              ),
                              child: FittedBox(
                                child: RepaintBoundary(
                                  key: _boundaries[i],
                                  child: widget.cards[i](choice),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.cards.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                for (var i = 0; i < widget.cards.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: i == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page ? c.accent : c.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          if (verses != null && (verses.before || verses.after))
            Padding(
              padding: side,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (verses.before)
                    chip(l.sharePreviousVerse, _before, (v) => _before = v),
                  if (verses.after)
                    chip(l.shareNextVerse, _after, (v) => _after = v),
                ],
              ),
            )
          else if (verses == null && name.isNotEmpty)
            Padding(
              padding: side,
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l.shareShowName,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                value: _showName,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _showName = v);
                },
              ),
            ),
          Padding(
            padding: side,
            child: FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(l.shareImage),
            ),
          ),
          if (text != null)
            Padding(
              padding: side,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  SharePlus.instance.share(ShareParams(text: text));
                },
                child: Text(l.shareAsText),
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders the card behind [boundary] at 1080 px wide into a PNG file.
Future<File> captureShareCard(GlobalKey boundary) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await render.toImage(
    pixelRatio: shareCardSize.width / render.size.width,
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final dir = await getTemporaryDirectory();
  final file = File(
    '${dir.path}/tadabr-${DateTime.now().millisecondsSinceEpoch}.png',
  );
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  return file;
}
