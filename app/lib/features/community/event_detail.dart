import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/app_icon.dart';
import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../share/share_cards.dart';
import 'community_api.dart';
import 'community_format.dart';

/// One event: when and where, who is going, and a way to join or report it.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  CommunityEvent? _live;
  bool _busy = false;

  @override
  void didUpdateWidget(EventDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _live = null;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(communityEventProvider(widget.id));
    final event = _live ?? async.asData?.value;
    if (event == null) {
      return Scaffold(
        backgroundColor: ScreenTint.bg(context),
        body: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _Missing(
            missing: error is CommunityException && error.missing,
            onRetry: () => ref.invalidate(communityEventProvider(widget.id)),
          ),
          data: (_) => const SizedBox.shrink(),
        ),
      );
    }
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Column(
        children: [
          // The buttons stay put; the rest of the hero scrolls.
          _HeroBar(
            event: event,
            onBack: () => Navigator.of(context).maybePop(),
            onShare: () => _share(context, event),
            onMore: () => event.mine ? _remove(event) : _report(event),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _Hero(event: event),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: _Body(
                    event: event,
                    onReport: () => _report(event),
                    onRemove: () => _remove(event),
                  ),
                ),
              ],
            ),
          ),
          _Footer(
            going: event.goingByMe,
            busy: _busy,
            onCalendar: () => _calendar(context, event),
            onGoing: () => _toggle(event),
          ),
        ],
      ),
    );
  }

  Future<void> _toggle(CommunityEvent event) async {
    setState(() => _busy = true);
    try {
      final device = await ref.read(communityDeviceProvider.future);
      final next = await ref
          .read(communityApiProvider)
          .toggleGoing(event.id, device: device);
      if (!mounted) return;
      setState(() => _live = next);
      ref.invalidate(communityEventsProvider);
    } on CommunityException {
      if (!mounted) return;
      _tell(AppLocalizations.of(context).communityFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _report(CommunityEvent event) async {
    final l = AppLocalizations.of(context);
    try {
      final device = await ref.read(communityDeviceProvider.future);
      await ref.read(communityApiProvider).report(event.id, device: device);
      ref.invalidate(communityEventsProvider);
      _tell(l.communityReported);
    } on CommunityException {
      _tell(l.communityFailed);
    }
  }

  Future<void> _remove(CommunityEvent event) async {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.communityRemove),
        content: Text(l.communityRemoveAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.communityCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.communityRemove),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      final device = await ref.read(communityDeviceProvider.future);
      await ref.read(communityApiProvider).delete(event.id, device: device);
      ref.invalidate(communityEventsProvider);
      if (mounted) Navigator.of(context).maybePop();
    } on CommunityException {
      _tell(l.communityFailed);
    }
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _share(BuildContext context, CommunityEvent event) {
    final date = communityLongDate(context, event.startsAt);
    Widget card(ShareBackground background) => EventShareCard(
      type: event.type,
      title: event.title,
      weekday: communityWeekday(context, event.startsAt),
      day: communityDayNumber(event.startsAt),
      month: communityMonth(context, event.startsAt),
      date: date,
      when: event.whenLine,
      place: event.place,
      area: event.area,
      about: event.about,
      background: background,
    );
    return showShareCard(
      context,
      card: (_) => card(eventBackgrounds.first),
      more: [for (final b in eventBackgrounds.skip(1)) (_) => card(b)],
      text:
          '${event.title}\n$date · ${event.whenLine}\n'
          '${event.place}, ${event.area}',
      nameSwitch: false,
    );
  }

  Future<void> _calendar(BuildContext context, CommunityEvent event) async {
    final start = DateTime.utc(
      event.startsAt.toLocal().year,
      event.startsAt.toLocal().month,
      event.startsAt.toLocal().day,
      12,
    );
    String stamp(DateTime value) =>
        DateFormat("yyyyMMdd'T'HHmmss'Z'").format(value.toUtc());
    final end = start.add(const Duration(hours: 2));
    final uri = Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': event.title,
      'dates': '${stamp(start)}/${stamp(end)}',
      'location': '${event.place}, ${event.area}',
      'details': event.about,
    });
    final l = AppLocalizations.of(context);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) _tell(l.communityFailed);
  }
}

class _Missing extends StatelessWidget {
  const _Missing({required this.missing, required this.onRetry});

  final bool missing;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              missing ? l.communityMissing : l.communityFailed,
              textAlign: TextAlign.center,
              style: t.text.bodyM.copyWith(color: t.color.ink),
            ),
            TextButton(onPressed: onRetry, child: Text(l.communityRetry)),
          ],
        ),
      ),
    );
  }
}

/// Back, share and more, on the hero's top colour.
class _HeroBar extends StatelessWidget {
  const _HeroBar({
    required this.event,
    required this.onBack,
    required this.onShare,
    required this.onMore,
  });

  final CommunityEvent event;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.tokens.color;
    return Container(
      color: c.hero1,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.viewPaddingOf(context).top + 8,
        16,
        8,
      ),
      child: Row(
        children: [
          _HeroButton(
            icon: Icons.arrow_back_rounded,
            tooltip: l.onbBack,
            onPressed: onBack,
          ),
          const Spacer(),
          _HeroButton(
            icon: Icons.ios_share_rounded,
            tooltip: l.readerShare,
            onPressed: onShare,
          ),
          const SizedBox(width: 8),
          _HeroButton(
            icon: Icons.more_horiz,
            tooltip: event.mine ? l.communityRemove : l.communityReport,
            onPressed: onMore,
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.hero1, c.hero2],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: c.onhero.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.menu_book_rounded, color: c.onhero, size: 40),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: c.goldsoft,
              borderRadius: BorderRadius.circular(t.radius.pill),
            ),
            child: Text(
              event.type,
              style: t.text.overline.copyWith(color: c.goldink),
            ),
          ),
          const SizedBox(height: 8),
          Text(event.title, style: t.text.displayL.copyWith(color: c.onhero)),
        ],
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: c.onhero.withValues(alpha: 0.16),
        foregroundColor: c.onhero,
        fixedSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.event,
    required this.onReport,
    required this.onRemove,
  });

  final CommunityEvent event;
  final VoidCallback onReport;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    final who = event.mine ? l.communityYou : event.posterName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: ScreenTint.cardDecoration(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  title: communityLongDate(context, event.startsAt),
                  subtitle: event.whenLine,
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  title: event.place,
                  subtitle: event.area,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _Map(event: event),
        if (event.about.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            l.communityAbout.toUpperCase(),
            style: t.text.overline.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          Text(event.about, style: t.text.bodyM.copyWith(color: c.ink)),
        ],
        if (event.link != null) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(event.link!),
              mode: LaunchMode.externalApplication,
            ),
            icon: Icon(Icons.link, color: c.accent),
            label: Text(
              event.link!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.text.bodyM.copyWith(color: c.accent),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: c.accentsoft,
              child: Icon(Icons.person, size: 18, color: c.accent),
            ),
            const SizedBox(width: 8),
            Text(
              l.communityGoing(event.going),
              style: t.text.labelM.copyWith(color: c.ink),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l.communityPosted(who, communityAgo(l, event.createdAt)),
          style: t.text.caption.copyWith(color: c.muted),
        ),
        if (event.alsoShared > 0) ...[
          const SizedBox(height: 4),
          Text(
            l.communityAlsoShared(event.alsoShared),
            style: t.text.caption.copyWith(color: c.muted),
          ),
        ],
        const SizedBox(height: 8),
        if (event.mine)
          TextButton.icon(
            onPressed: onRemove,
            icon: AppIcon.bin(color: c.muted, size: 18),
            label: Text(
              l.communityRemove,
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
          )
        else
          TextButton.icon(
            onPressed: onReport,
            icon: Icon(Icons.flag_outlined, size: 18, color: c.muted),
            label: Text(
              l.communityReport,
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: c.accent, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.text.labelL.copyWith(color: c.ink)),
              const SizedBox(height: 2),
              Text(subtitle, style: t.text.caption.copyWith(color: c.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Map extends StatelessWidget {
  const _Map({required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    return ClipRRect(
      borderRadius: BorderRadius.circular(t.radius.card),
      child: Material(
        color: c.accentsoft,
        child: SizedBox(
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.place, color: c.accent, size: 36),
              Positioned(
                bottom: 12,
                child: TextButton(
                  onPressed: () => launchUrl(
                    Uri.https('www.google.com', '/maps/search/', {
                      'api': '1',
                      'query': '${event.place}, ${event.area}',
                    }),
                    mode: LaunchMode.externalApplication,
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: c.surface,
                    foregroundColor: c.ink,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: Text(l.communityOpenMaps),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.going,
    required this.busy,
    required this.onCalendar,
    required this.onGoing,
  });

  final bool going;
  final bool busy;
  final VoidCallback onCalendar;
  final VoidCallback onGoing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: context.tokens.color.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: TadabrButton(
                label: l.communityAddCalendar,
                onPressed: onCalendar,
                kind: TadabrButtonKind.secondary,
              ),
            ),
            Expanded(
              child: TadabrButton(
                label: going ? l.communityGoingNow : l.communityImGoing,
                onPressed: busy ? null : onGoing,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
