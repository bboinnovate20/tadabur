import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/fonts.dart';
import '../../design_system/tokens_ext.dart';
import '../theme_providers.dart';
import 'mushaf_debug_screen.dart';
import 'script_fonts_section.dart';

/// Sample strings for the font specimens. The Arabic here is the app name,
/// the alphabet and digits only: Quran, hadith and dua text always comes from
/// the catalog, never typed by hand.
const _latinSample = 'Tadabr: a little deen every day. ʿilm, ḥadīth, ẓuhr';
const _arabicSample = 'تَدَبُّر';
const _arabicLetters =
    'ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل م ن ه و ي';
const _arabicDigits = '٠ ١ ٢ ٣ ٤ ٥ ٦ ٧ ٨ ٩';

/// Debug-only page showing every token and font in the current theme, so the
/// app can be checked against Figma. Replaced by the tab shell in T12.
class DesignSystemScreen extends ConsumerWidget {
  const DesignSystemScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final colors = <String, Color>{
      'bg': c.bg,
      'surface': c.surface,
      'ink': c.ink,
      'muted': c.muted,
      'line': c.line,
      'accent': c.accent,
      'onaccent': c.onaccent,
      'accentsoft': c.accentsoft,
      'gold': c.gold,
      'goldhi': c.goldhi,
      'goldsoft': c.goldsoft,
      'goldink': c.goldink,
      'hero1': c.hero1,
      'hero2': c.hero2,
      'onhero': c.onhero,
    };
    final styles = <String, TextStyle>{
      'Display XL': t.text.displayXL,
      'Display L': t.text.displayL,
      'Display M': t.text.displayM,
      'Body L': t.text.bodyL,
      'Body M': t.text.bodyM,
      'Label L': t.text.labelL,
      'Label M': t.text.labelM,
      'Caption': t.text.caption,
      'Overline': t.text.overline,
    };
    final arabicStyles = <String, TextStyle>{
      'Arabic XL': t.text.arabicXL,
      'Arabic L': t.text.arabicL,
      'Arabic M': t.text.arabicM,
    };
    Widget heading(String s) => Padding(
      padding: EdgeInsets.only(top: t.space.xl, bottom: t.space.m),
      child: Text(
        s.toUpperCase(),
        style: t.text.overline.copyWith(color: c.muted),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(t.space.gutter),
          children: [
            Text(
              'Tadabr design system',
              style: t.text.displayL.copyWith(color: c.ink),
            ),
            SizedBox(height: t.space.xs),
            Text(
              'Tahajjud · light and dark',
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
            SizedBox(height: t.space.m),
            Wrap(
              spacing: t.space.s,
              children: [
                for (final mode in ThemeMode.values)
                  ChoiceChip(
                    label: Text(mode.name),
                    selected: ref.watch(themeModeProvider) == mode,
                    onSelected: (_) =>
                        ref.read(themeModeProvider.notifier).set(mode),
                  ),
              ],
            ),

            heading('Fonts'),
            for (final font in tadabrFonts) _FontCard(font: font),
            const _MushafFontCard(),

            heading('Quran scripts (download on demand)'),
            const ScriptFontsSection(),

            heading('Type styles'),
            for (final e in styles.entries)
              Padding(
                padding: EdgeInsets.only(bottom: t.space.s),
                child: Text(e.key, style: e.value.copyWith(color: c.ink)),
              ),
            for (final e in arabicStyles.entries)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      e.key,
                      style: t.text.caption.copyWith(color: c.muted),
                    ),
                  ),
                  Text(
                    _arabicSample,
                    textDirection: TextDirection.rtl,
                    style: e.value.copyWith(color: c.ink),
                  ),
                ],
              ),

            heading('Colours'),
            Wrap(
              spacing: t.space.s,
              runSpacing: t.space.s,
              children: [
                for (final e in colors.entries)
                  SizedBox(
                    width: 64,
                    child: Column(
                      children: [
                        Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: e.value,
                            borderRadius: BorderRadius.circular(t.radius.card),
                            border: Border.all(color: c.line),
                          ),
                        ),
                        SizedBox(height: t.space.xs),
                        Text(
                          e.key,
                          style: t.text.caption.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            heading('Surfaces'),
            Container(
              padding: EdgeInsets.all(t.space.l),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c.hero1, c.hero2]),
                borderRadius: BorderRadius.circular(t.radius.card),
                boxShadow: t.cardShadow,
              ),
              child: Text(
                'Hero card',
                style: t.text.labelL.copyWith(color: c.onhero),
              ),
            ),
            SizedBox(height: t.space.l),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: t.space.xl,
                vertical: t.space.m,
              ),
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(t.radius.button),
              ),
              child: Text(
                'Button',
                textAlign: TextAlign.center,
                style: t.text.labelL.copyWith(color: c.onaccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontCard extends StatelessWidget {
  const _FontCard({required this.font});

  final TadabrFont font;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final weightNames = font.weights
        .map((w) => w == FontWeight.w600 ? 'SemiBold 600' : 'Regular 400')
        .join(' · ');
    TextStyle sample(FontWeight w, double size) => TextStyle(
      fontFamily: font.family,
      fontWeight: w,
      fontSize: size,
      height: font.arabic ? 1.8 : 1.3,
      color: c.ink,
    );
    return Container(
      margin: EdgeInsets.only(bottom: t.space.m),
      padding: EdgeInsets.all(t.space.l),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(t.radius.card),
        boxShadow: t.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(font.family, style: t.text.labelL.copyWith(color: c.ink)),
          SizedBox(height: t.space.xs),
          Text(font.role, style: t.text.caption.copyWith(color: c.muted)),
          SizedBox(height: t.space.m),
          if (font.arabic) ...[
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _arabicSample,
                textDirection: TextDirection.rtl,
                style: sample(FontWeight.w400, 40),
              ),
            ),
            Text(
              _arabicLetters,
              textDirection: TextDirection.rtl,
              style: sample(FontWeight.w400, 22),
            ),
            Text(
              _arabicDigits,
              textDirection: TextDirection.rtl,
              style: sample(FontWeight.w400, 22),
            ),
          ] else
            for (final w in font.weights)
              Padding(
                padding: EdgeInsets.only(bottom: t.space.xs),
                child: Text(
                  _latinSample,
                  style: sample(w, font.family == 'DM Serif Display' ? 24 : 17),
                ),
              ),
          SizedBox(height: t.space.s),
          Text(weightNames, style: t.text.caption.copyWith(color: c.muted)),
          Text(font.credit, style: t.text.caption.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}

/// DigitalKhatt is drawn by the mushaf engine, not by Flutter text, so its
/// specimen is a live page from dk_mushaf. Tap it to open the page.
class _MushafFontCard extends StatefulWidget {
  const _MushafFontCard();

  @override
  State<_MushafFontCard> createState() => _MushafFontCardState();
}

class _MushafFontCardState extends State<_MushafFontCard> {
  final _page = loadPage293();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      padding: EdgeInsets.all(t.space.l),
      decoration: BoxDecoration(
        color: c.accentsoft,
        borderRadius: BorderRadius.circular(t.radius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DigitalKhatt (mushaf page)',
            style: t.text.labelL.copyWith(color: c.ink),
          ),
          SizedBox(height: t.space.xs),
          Text(
            'Drawn by the mushaf engine with stretched letters and tajweed colours. MIT licence.',
            style: t.text.caption.copyWith(color: c.muted),
          ),
          SizedBox(height: t.space.m),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MushafDebugScreen(),
              ),
            ),
            child: MushafPage(future: _page),
          ),
          SizedBox(height: t.space.s),
          Text(
            'Page 293 · tap to open',
            style: t.text.caption.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
