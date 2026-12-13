import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart' show Animate;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The guide (a scalloped seal with a star) and its speech bubble.
///
/// It arrives like a chat message: the avatar pops in, the bubble grows out of
/// it, three typing dots show briefly, then the message fades in. A later
/// change of [message] just cross-fades. Reduced motion: the message shows at once.
class GuideBubble extends StatefulWidget {
  const GuideBubble({super.key, required this.message});

  final String message;

  @override
  State<GuideBubble> createState() => _GuideBubbleState();
}

class _GuideBubbleState extends State<GuideBubble>
    with SingleTickerProviderStateMixin {
  static const _typingFor = Duration(milliseconds: 750);
  late final AnimationController _dots = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _typing = true;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _typing = false;
      _dots.stop();
      _timer?.cancel();
    } else if (_typing && _timer == null) {
      _dots.repeat();
      _timer = Timer(_typingFor, () {
        if (!mounted) return;
        _dots.stop();
        setState(() => _typing = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final message = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: easeOutStrong,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
      child: _typing
          ? _TypingDots(
              key: const ValueKey('typing'),
              controller: _dots,
              color: c.muted,
            )
          : Text(
              widget.message,
              key: ValueKey(widget.message),
              style: t.text.bodyM.copyWith(color: c.ink),
            ),
    );
    return Semantics(
      label: widget.message,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GuideAvatar().enter(
              context,
              dy: 0,
              scaleFrom: 0.6,
              curve: Curves.easeOutBack,
              duration: const Duration(milliseconds: 420),
            ),
            const SizedBox(width: 10),
            Expanded(
              child:
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      border: Border.all(color: c.line),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: easeOutStrong,
                      alignment: Alignment.topLeft,
                      child: message,
                    ),
                  ).enter(
                    context,
                    delay: const Duration(milliseconds: 140),
                    dy: 0,
                    scaleFrom: 0.85,
                    alignment: Alignment.topLeft,
                    duration: const Duration(milliseconds: 360),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three dots bobbing one after another, like someone typing.
class _TypingDots extends StatelessWidget {
  const _TypingDots({super.key, required this.controller, required this.color});

  final AnimationController controller;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 21,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Transform.translate(
                offset: Offset(
                  0,
                  -3 *
                      math.max(
                        0,
                        math.sin(2 * math.pi * (controller.value - i * 0.15)),
                      ),
                ),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 40 × 40 guide avatar. The SVG carries its own shadow margin, so it is laid
/// out at its full size and allowed to overflow the 40 box, as in Figma.
class GuideAvatar extends StatelessWidget {
  const GuideAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: OverflowBox(
        maxWidth: 46.31,
        maxHeight: 45.82,
        alignment: const Alignment(0, 0.25),
        child: SvgPicture.asset(
          'assets/onboarding/guide_avatar.svg',
          width: 46.31,
          height: 45.82,
        ),
      ),
    );
  }
}

/// Back arrow, progress bar and an optional Skip link (Figma "Top bar").
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.progress,
    this.onBack,
    this.onSkip,
  });

  final double progress;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  static const height = 44.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.only(left: 6, right: 14),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: l.onbBack,
              child: InkResponse(
                onTap: onBack,
                radius: 22,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: SvgPicture.asset(
                    'assets/onboarding/back.svg',
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(c.ink, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                value: '${(progress * 100).round()}%',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      children: [
                        Positioned.fill(child: ColoredBox(color: c.line)),
                        AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          alignment: Alignment.centerLeft,
                          heightFactor: 1,
                          widthFactor: progress.clamp(0.0, 1.0),
                          child: ColoredBox(color: c.accent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (onSkip != null)
              TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  l.onbSkip,
                  style: t.text.labelM.copyWith(color: c.muted),
                ),
              )
            else
              const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}

/// Layout shared by the light onboarding steps: top bar, scrollable content
/// (24 gutters, 16 top) and a footer pinned to the bottom (12 top, 34 bottom).
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.content,
    required this.footer,
    this.spacing = 20,
    this.title,
    this.largeTitle = false,
    this.centreTitle = false,
  });

  /// When set, the title is pinned at the top and [content] is centred in the
  /// space left above the footer (scrolling if it doesn't fit).
  final String? title;

  /// Show [title] in Display/XL (34) instead of Display/L (28).
  final bool largeTitle;

  /// Put [title] in the centred group with the content instead of pinning it
  /// at the top.
  final bool centreTitle;
  final List<Widget> content;
  final List<Widget> footer;
  final double spacing;

  /// The content column. Items with their own motion (the chat-style guide
  /// bubble, staggered lists) are left as they are; the rest enter one by one.
  Widget _items(BuildContext context, {required int firstDelay}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < content.length; i++) ...[
        if (i > 0) SizedBox(height: spacing),
        content[i] is GuideBubble || content[i] is Animate
            ? content[i]
            : content[i].enter(
                context,
                delay: Duration(milliseconds: firstDelay + 50 * i.clamp(0, 8)),
              ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.color.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Room for the flow's persistent top bar (see OnboardingFlow).
            const SizedBox(height: OnboardingTopBar.height),
            Expanded(
              child: title == null
                  ? SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        t.space.xl,
                        16,
                        t.space.xl,
                        16,
                      ),
                      child: _items(context, firstDelay: 120),
                    )
                  : LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: t.space.xl),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight),
                          child: centreTitle
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      spacing: 24,
                                      children: [
                                        OnboardingTitle(
                                          title!,
                                          large: largeTitle,
                                        ).enter(context),
                                        _items(context, firstDelay: 160),
                                      ],
                                    ),
                                  ),
                                )
                              : _TitleAboveCentred(
                                  children: [
                                    OnboardingTitle(
                                      title!,
                                      large: largeTitle,
                                    ).enter(context),
                                    _items(context, firstDelay: 160),
                                  ],
                                ),
                        ),
                      ),
                    ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 34),
              child: Padding(
                padding: EdgeInsets.fromLTRB(t.space.xl, 12, t.space.xl, 0),
                child: Column(mainAxisSize: MainAxisSize.min, children: footer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page title in Display/L.
class OnboardingTitle extends StatelessWidget {
  const OnboardingTitle(this.text, {super.key, this.large = false});
  final String text;

  /// Display/XL (34) instead of Display/L (28).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      header: true,
      child: Text(
        text,
        style: (large ? t.text.displayXL : t.text.displayL).copyWith(
          color: t.color.ink,
        ),
      ),
    );
  }
}

/// White card with a line border and the card shadow.
class OnboardingCard extends StatelessWidget {
  const OnboardingCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: t.color.surface,
        border: Border.all(color: t.color.line),
        borderRadius: BorderRadius.circular(t.radius.card),
        boxShadow: t.cardShadow,
      ),
      child: child,
    );
  }
}

/// The deep purple background used by Welcome, the committed state and All set.
class HeroBackground extends StatelessWidget {
  const HeroBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.hero1, c.hero2],
        ),
      ),
      child: child,
    );
  }
}

/// Lays out [children] = [title, content]: the title near the top, and the
/// content centred on the whole area (as if the title weren't there). If the
/// content would reach the title it moves down instead, and the box grows so
/// the page scrolls. Uses real child sizes, not intrinsic estimates.
class _TitleAboveCentred extends MultiChildRenderObjectWidget {
  const _TitleAboveCentred({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleAboveCentred();
}

class _TitleParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleAboveCentred extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleParentData> {
  static const titleTop = 50.0, titleGap = 20.0, bottomPad = 16.0;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleParentData) {
      child.parentData = _TitleParentData();
    }
  }

  @override
  void performLayout() {
    final title = firstChild!, content = childAfter(title)!;
    final w = constraints.maxWidth;
    final childConstraints = BoxConstraints.tightFor(width: w);
    title.layout(childConstraints, parentUsesSize: true);
    content.layout(childConstraints, parentUsesSize: true);
    final minH = constraints.minHeight;
    final titleBlock = titleTop + title.size.height + titleGap;
    final centred = (minH - content.size.height) / 2;
    final contentTop = centred > titleBlock ? centred : titleBlock;
    (title.parentData! as _TitleParentData).offset = const Offset(0, titleTop);
    (content.parentData! as _TitleParentData).offset = Offset(0, contentTop);
    final h = contentTop + content.size.height + bottomPad;
    size = constraints.constrain(Size(w, h > minH ? h : minH));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
