import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/guide_character.dart';
import '../../../components/motion.dart';
import '../../../components/tadabr_button.dart';
import '../../../components/typed_text.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../name_meaning/name_meanings.dart';
import '../onboarding_data.dart';
import '../onboarding_state.dart';
import '../widgets/onboarding_frame.dart';

/// 01 Welcome.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final quran = ref.watch(onboardingQuranProvider).value;
    final onHero = c.onhero;
    return HeroBackground(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: t.space.xl,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.sizeOf(context).height * 0.6,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const _LogoMark().enter(
                        context,
                        dy: 0,
                        scaleFrom: 0.94,
                        duration: const Duration(milliseconds: 600),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        l.appTitle,
                        style: t.text.displayXL.copyWith(
                          fontSize: 44,
                          height: 50 / 44,
                          color: onHero,
                        ),
                      ).enter(
                        context,
                        delay: const Duration(milliseconds: 350),
                        dy: 40,
                        duration: const Duration(milliseconds: 800),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.onbWelcomeTagline,
                        textAlign: TextAlign.center,
                        style: t.text.bodyL.copyWith(
                          color: onHero.withValues(alpha: 0.85),
                        ),
                      ).enter(
                        context,
                        delay: const Duration(milliseconds: 600),
                        dy: 20,
                        duration: const Duration(milliseconds: 800),
                      ),
                      const SizedBox(height: 56),
                      if (quran != null)
                        Column(
                          children: [
                            Text(
                              quran.welcomeExcerpt,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: t.text.arabicL.copyWith(color: onHero),
                            ),
                            Text(
                              '“${quran.welcomeTranslation}”',
                              textAlign: TextAlign.center,
                              style: t.text.bodyM.copyWith(
                                color: onHero.withValues(alpha: 0.85),
                              ),
                            ),
                            Text(
                              '${quran.welcomeSurahName} ${quran.welcomeRef}',
                              style: t.text.caption.copyWith(color: c.goldhi),
                            ),
                          ],
                        ).enter(
                          context,
                          delay: const Duration(milliseconds: 900),
                          dy: 8,
                          blur: 10,
                          duration: const Duration(milliseconds: 900),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(t.space.xl, 12, t.space.xl, 34),
              child: Column(
                children: [
                  TadabrButton(
                    label: l.onbWelcomeBegin,
                    kind: TadabrButtonKind.onHero,
                    onPressed: () =>
                        ref.read(onboardingProvider.notifier).next(),
                  ),
                  const SizedBox(height: 4),
                  TadabrButton(
                    label: l.onbWelcomeHaveAccount,
                    kind: TadabrButtonKind.text,
                    textColor: onHero,
                    onPressed: () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l.onbAccountsLater)),
                      ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 120 logo mark with its gold glow. The SVG includes a shadow margin, so
/// it is drawn at 178 and overflows the 120 box, as in Figma.
class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x2EC9A34D), blurRadius: 18)],
      ),
      child: OverflowBox(
        maxWidth: 178,
        maxHeight: 178.49,
        child: SvgPicture.asset(
          'assets/onboarding/logo_tadabr.svg',
          width: 178,
          height: 178.49,
          semanticsLabel: AppLocalizations.of(context).appTitle,
        ),
      ),
    );
  }
}

/// 02 Name.
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  late final controller = TextEditingController(
    text: ref.read(onboardingProvider).name,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _continue() {
    final name = controller.text.trim();
    if (name.isEmpty) return;
    final n = ref.read(onboardingProvider.notifier);
    n.update((a) => a.copyWith(name: name));
    n.next();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return OnboardingPage(
      content: [
        GuideBubble(message: l.onbNameGuide),
        // Sits the question nearer the middle of the screen.
        SizedBox(
          height: (MediaQuery.sizeOf(context).height * 0.12).clamp(40.0, 120.0),
        ),
        Column(
          spacing: 5,
          children: [
            Text(
              l.onbNameLabel,
              style: t.text.labelL.copyWith(
                fontSize: 18,
                height: 24 / 18,
                color: c.muted,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: controller,
              autofocus: true,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              cursorColor: c.accent,
              cursorWidth: 2,
              cursorHeight: 34,
              style: t.text.displayXL.copyWith(color: c.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                counterText: '',
                isCollapsed: true,
                hintText: l.onbNamePlaceholder,
                hintStyle: t.text.displayXL.copyWith(
                  color: c.muted.withValues(alpha: 0.4),
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _continue(),
            ),
            const SizedBox(height: 20),
            Text(
              l.onbNameHint,
              textAlign: TextAlign.center,
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
          ],
        ),
      ],
      footer: [
        TadabrButton(
          label: l.onbContinue,
          onPressed: controller.text.trim().isEmpty ? null : _continue,
        ),
      ],
    );
  }
}

/// 02b The meaning of the name, from the reviewed list. Only reached for
/// names on that list; any other name skips straight to the next step.
/// 02b: the meaning of the person's name, told as a small discovery. The
/// guide speaks, the meaning types itself out, then the righteous people who
/// carried the name appear. Only reviewed entries are shown.
class NameMeaningScreen extends ConsumerStatefulWidget {
  const NameMeaningScreen({super.key});

  @override
  ConsumerState<NameMeaningScreen> createState() => _NameMeaningScreenState();
}

class _NameMeaningScreenState extends ConsumerState<NameMeaningScreen> {
  var _typing = false, _told = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final name = ref.watch(onboardingProvider.select((a) => a.name));
    final n = ref.read(onboardingProvider.notifier);
    final entry = ref.watch(nameDirectoryProvider).lookUp(name);
    // The flow never shows this screen without an entry; stay blank if it does.
    if (entry == null) return const SizedBox.shrink();
    Widget overline(String s) =>
        Text(s, style: t.text.overline.copyWith(color: c.accent));
    // Shown once the meaning is told.
    Widget after(Widget child, int order) => AnimatedOpacity(
      opacity: _told ? 1 : 0,
      duration: const Duration(milliseconds: 420),
      curve: Interval(order * 0.15, 1, curve: easeOutStrong),
      child: AnimatedSlide(
        offset: _told ? Offset.zero : const Offset(0, 0.08),
        duration: const Duration(milliseconds: 460),
        curve: easeOutStrong,
        child: child,
      ),
    );
    return OnboardingPage(
      spacing: 16,
      content: [
        _GuideHero(talking: _typing),
        OnboardingCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                spacing: 6,
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 16, color: c.gold),
                  overline(l.discoverTitle.toUpperCase()),
                ],
              ).enter(context, delay: const Duration(milliseconds: 260)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      style: t.text.displayXL.copyWith(color: c.ink),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      entry.arabic,
                      textDirection: TextDirection.rtl,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.arabicL.copyWith(color: c.accent),
                    ),
                  ),
                ],
              ).enter(
                context,
                delay: const Duration(milliseconds: 340),
                duration: const Duration(milliseconds: 420),
                blur: 6,
              ),
              overline(l.onbMeaningLabel),
              TypedText(
                text: entry.meaning,
                delay: const Duration(milliseconds: 900),
                // Slower than the default: the meaning is the discovery here.
                rate: 20,
                style: t.text.bodyL.copyWith(color: c.ink),
                onTyping: (v) {
                  if (!mounted) return;
                  setState(() {
                    _typing = v;
                    if (!v) _told = true;
                  });
                },
              ),
              if (entry.bearers.isNotEmpty)
                after(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Divider(height: 14, color: c.line),
                      overline(l.onbMeaningBearers),
                      for (final b in entry.bearers)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            SvgPicture.asset(
                              'assets/onboarding/commitment_icon.svg',
                              width: 28,
                              height: 28,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.name,
                                    style: t.text.labelL.copyWith(color: c.ink),
                                  ),
                                  Text(
                                    b.note,
                                    style: t.text.caption.copyWith(
                                      color: c.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  0,
                ),
            ],
          ),
        ).enter(context, delay: const Duration(milliseconds: 180), dy: 16),
        if (entry.sources.isNotEmpty)
          after(
            Text(
              l.onbMeaningReviewedSources(entry.sources.length),
              style: t.text.caption.copyWith(color: c.muted),
            ),
            1,
          ),
      ],
      footer: [TadabrButton(label: l.onbContinue, onPressed: n.next)],
    );
  }
}

/// The guide with a soft glow behind him and a few sparkles, as if he has
/// just found something to tell.
class _GuideHero extends StatelessWidget {
  const _GuideHero({required this.talking});
  final bool talking;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    const size = 132.0;
    Widget sparkle(double dx, double dy, double s, int delay) => Positioned(
      left: dx,
      top: dy,
      child: Icon(Icons.auto_awesome_rounded, size: s, color: c.gold).enter(
        context,
        delay: Duration(milliseconds: 420 + delay),
        duration: const Duration(milliseconds: 520),
        dy: 0,
        scaleFrom: 0.2,
        curve: Curves.easeOutBack,
      ),
    );
    return Center(
      child: SizedBox(
        width: 220,
        height: size + 8,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              bottom: 6,
              child:
                  Container(
                    width: 170,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [c.goldsoft, c.accentsoft.withValues(alpha: 0)],
                      ),
                    ),
                  ).enter(
                    context,
                    duration: const Duration(milliseconds: 600),
                    dy: 0,
                    scaleFrom: 0.6,
                  ),
            ),
            GuideCharacter(size: size, talking: talking).enter(
              context,
              delay: const Duration(milliseconds: 80),
              duration: const Duration(milliseconds: 560),
              dy: 18,
              scaleFrom: 0.75,
              alignment: Alignment.bottomCenter,
              curve: Curves.easeOutBack,
            ),
            sparkle(14, 26, 18, 0),
            sparkle(182, 12, 14, 120),
            sparkle(196, 70, 10, 220),
          ],
        ),
      ),
    );
  }
}
