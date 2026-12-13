import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import 'community_api.dart';
import 'community_format.dart';

/// Community tab: events people in one country can see and share.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  /// Events is the part that exists. Private circles stay a placeholder.
  bool _events = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    final country = ref.watch(communityCountryProvider);
    final filter = ref.watch(communityFilterProvider);
    final events = ref.watch(communityEventsProvider);
    final pad = MediaQuery.viewPaddingOf(context);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The header stays put; only what is under it scrolls.
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.space.gutter,
              pad.top + t.space.m,
              t.space.gutter,
              12,
            ),
            child: Row(
              children: [
                if (context.canPop()) const BackButton(),
                Expanded(
                  child: Text(
                    l.tabCommunity,
                    style: t.text.displayL.copyWith(color: c.ink),
                  ),
                ),
                IconButton(
                  tooltip: l.communityShare,
                  onPressed: () => context.push('/community/new'),
                  style: IconButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: c.onaccent,
                    fixedSize: const Size(40, 40),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 22),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                t.space.gutter,
                4,
                t.space.gutter,
                pad.bottom + 24,
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _CountryChip(
                    country: country,
                    onTap: () => _pickCountry(context),
                  ),
                ),
                if (communityUrl.isEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l.communityLocal,
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
                ],
                const SizedBox(height: 16),
                _Segment(
                  events: _events,
                  onChanged: (value) => setState(() => _events = value),
                ),
                const SizedBox(height: 16),
                if (!_events)
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Text(
                      l.communityPrivateLater,
                      textAlign: TextAlign.center,
                      style: t.text.bodyM.copyWith(color: c.muted),
                    ),
                  )
                else ...[
                  const _Filters(),
                  const SizedBox(height: 20),
                  ..._sections(context, events, country, filter),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(
    BuildContext context,
    AsyncValue<List<CommunityEvent>> events,
    String country,
    CommunityFilter filter,
  ) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    return switch (events) {
      AsyncData(:final value) => _grouped(context, value, country, filter),
      AsyncError() => [
        Text(l.communityFailed, style: t.text.bodyM.copyWith(color: c.ink)),
        TextButton(
          onPressed: () => ref.invalidate(communityEventsProvider),
          child: Text(l.communityRetry),
        ),
      ],
      _ => const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    };
  }

  List<Widget> _grouped(
    BuildContext context,
    List<CommunityEvent> events,
    String country,
    CommunityFilter filter,
  ) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final week = <CommunityEvent>[];
    final later = <CommunityEvent>[];
    for (final event in events) {
      final day = communityDay(event.startsAt);
      if (day.isBefore(communityDay(now))) continue;
      if (communityInThisWeek(event.startsAt, now)) {
        week.add(event);
      } else {
        later.add(event);
      }
    }
    if (filter.week) {
      if (week.isEmpty) return [_empty(context, l.communityNoneWeek)];
      return _block(context, l.communityThisWeek, week);
    }
    if (week.isEmpty && later.isEmpty) {
      return [_empty(context, l.communityEmpty(country))];
    }
    return [
      if (week.isNotEmpty) ..._block(context, l.communityThisWeek, week),
      if (later.isNotEmpty) ..._block(context, l.communityLater, later),
    ];
  }

  Widget _empty(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Text(
        message,
        style: context.tokens.text.bodyM.copyWith(
          color: context.tokens.color.muted,
        ),
      ),
    );
  }

  List<Widget> _block(
    BuildContext context,
    String title,
    List<CommunityEvent> events,
  ) {
    final t = context.tokens;
    return [
      Text(
        title.toUpperCase(),
        style: t.text.overline.copyWith(color: t.color.muted),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < events.length; i++) ...[
        if (i > 0) const SizedBox(height: 12),
        _EventCard(
          event: events[i],
          onTap: () => context.push('/community/event/${events[i].id}'),
        ),
      ],
      const SizedBox(height: 20),
    ];
  }

  Future<void> _pickCountry(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: ScreenTint.card(context),
      builder: (context) => const _CountrySheet(),
    );
  }
}

class _CountryChip extends StatelessWidget {
  const _CountryChip({required this.country, required this.onTap});

  final String country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: c.accentsoft,
      borderRadius: BorderRadius.circular(t.radius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on, size: 16, color: c.accent),
              const SizedBox(width: 6),
              Text(country, style: t.text.labelM.copyWith(color: c.accent)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.events, required this.onChanged});

  final bool events;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.accentsoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _pill(context, !events, l.communityPrivate, () => onChanged(false)),
          _pill(context, events, l.communityEvents, () => onChanged(true)),
        ],
      ),
    );
  }

  Widget _pill(
    BuildContext context,
    bool selected,
    String label,
    VoidCallback onTap,
  ) {
    final t = context.tokens;
    final c = t.color;
    return Expanded(
      child: Material(
        color: selected ? c.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: t.text.labelM.copyWith(color: selected ? c.ink : c.muted),
            ),
          ),
        ),
      ),
    );
  }
}

class _Filters extends ConsumerWidget {
  const _Filters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final selected = ref.watch(communityFilterProvider);
    final chips = <(CommunityFilter, String)>[
      (const CommunityFilter.all(), l.communityAll),
      (const CommunityFilter.week(), l.communityThisWeek),
      for (final kind in eventKinds)
        (CommunityFilter.type(kind.value), kind.filter),
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (filter, label) = chips[i];
          return _FilterChip(
            label: label,
            selected: filter == selected,
            onTap: () =>
                ref.read(communityFilterProvider.notifier).select(filter),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: selected ? c.accent : c.surface,
      shape: StadiumBorder(
        side: selected ? BorderSide.none : BorderSide(color: c.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Center(
            child: Text(
              label,
              style: t.text.labelM.copyWith(
                color: selected ? c.onaccent : c.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.onTap});

  final CommunityEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    final where = event.area == event.place
        ? event.place
        : '${event.place} · ${event.area}';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: onTap,
        child: Ink(
          decoration: ScreenTint.cardDecoration(context),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _DateBlock(when: event.startsAt),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TypePill(type: event.type),
                    const SizedBox(height: 6),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: c.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            where,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.text.caption.copyWith(color: c.muted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 14, color: c.muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${event.timeLabel} · ${l.communityGoing(event.going)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.text.caption.copyWith(color: c.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.when});

  final DateTime when;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return SizedBox(
      width: 56,
      height: 64,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.accentsoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              communityWeekday(context, when).toUpperCase(),
              style: t.text.overline.copyWith(color: c.accent, height: 1),
            ),
            Text(
              communityDayNumber(when),
              style: t.text.displayM.copyWith(color: c.ink, height: 1.1),
            ),
            Text(
              communityMonth(context, when).toUpperCase(),
              style: t.text.overline.copyWith(color: c.muted, height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.goldsoft,
        borderRadius: BorderRadius.circular(t.radius.pill),
      ),
      child: Text(type, style: t.text.overline.copyWith(color: c.goldink)),
    );
  }
}

class _CountrySheet extends ConsumerStatefulWidget {
  const _CountrySheet();

  @override
  ConsumerState<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends ConsumerState<_CountrySheet> {
  final _other = TextEditingController();

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  Future<void> _choose(String country) async {
    await ref.read(communityCountryProvider.notifier).choose(country);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final current = ref.watch(communityCountryProvider);
    final names = [
      if (!communityCountries.contains(current)) current,
      ...communityCountries,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: 420,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                controller: _other,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(labelText: l.communityOtherCountry),
                onSubmitted: _choose,
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final name in names)
                    ListTile(
                      title: Text(name, style: t.text.bodyM),
                      trailing: name == current
                          ? Icon(Icons.check_rounded, color: t.color.accent)
                          : null,
                      onTap: () => _choose(name),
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
