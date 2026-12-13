import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart';
import 'community_api.dart';
import 'community_format.dart';

/// The form for posting an event people in the chosen country can see.
class ShareEventScreen extends ConsumerStatefulWidget {
  const ShareEventScreen({super.key});

  @override
  ConsumerState<ShareEventScreen> createState() => _ShareEventScreenState();
}

class _ShareEventScreenState extends ConsumerState<ShareEventScreen> {
  final _title = TextEditingController();
  final _place = TextEditingController();
  final _about = TextEditingController();
  final _link = TextEditingController();
  String? _type;
  DateTime? _date;
  String? _time;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _about.dispose();
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final c = t.color;
    final country = ref.watch(communityCountryProvider);
    final pad = MediaQuery.viewPaddingOf(context);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      bottomNavigationBar: Material(
        color: c.surface,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, pad.bottom + 12),
          child: TadabrButton(
            label: l.communityPost,
            onPressed: _busy ? null : _post,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The header stays put; only what is under it scrolls.
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.space.gutter,
              pad.top + 8,
              t.space.gutter,
              12,
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: l.communityClose,
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: IconButton.styleFrom(
                    backgroundColor: c.surface,
                    foregroundColor: c.ink,
                    fixedSize: const Size(40, 40),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.communityShare,
                    style: t.text.displayM.copyWith(color: c.ink),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                t.space.gutter,
                8,
                t.space.gutter,
                24,
              ),
              children: [
                TextField(
                  controller: _title,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 120,
                  decoration: _decoration(l.communityName)
                      .copyWith(counterText: ''),
                ),
                const SizedBox(height: 16),
                Text(
                  l.communityType.toUpperCase(),
                  style: t.text.overline.copyWith(color: c.muted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final kind in eventKinds)
                      _KindChip(
                        label: kind.value,
                        selected: _type == kind.value,
                        onTap: () => setState(() => _type = kind.value),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _picker(l.communityDate, _dateLabel(), _pickDate),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _picker(l.communityTime, _timeLabel(), _pickTime),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _place,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 200,
                  decoration: _decoration(l.communityPlace)
                      .copyWith(counterText: ''),
                ),
                const SizedBox(height: 6),
                Text(
                  l.communityPlaceHint,
                  style: t.text.caption.copyWith(color: c.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _about,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 2000,
                  decoration: _decoration(
                    l.communityAbout,
                    hint: l.communityAboutHint,
                  ).copyWith(counterText: ''),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _link,
                  keyboardType: TextInputType.url,
                  maxLength: 300,
                  decoration: _decoration(
                    l.communityLink,
                    hint: l.communityLinkHint,
                  ).copyWith(counterText: ''),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.accentsoft,
                    borderRadius: BorderRadius.circular(t.radius.card),
                  ),
                  child: Text(
                    l.communityNote(country),
                    style: t.text.caption.copyWith(color: c.ink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dateLabel() {
    final l = AppLocalizations.of(context);
    final date = _date;
    if (date == null) return l.communityAddDate;
    return communityLongDate(context, date);
  }

  String _timeLabel() => _time ?? AppLocalizations.of(context).communityAddTime;

  Widget _picker(String label, String value, VoidCallback onTap) {
    final t = context.tokens;
    final c = t.color;
    final empty =
        value == AppLocalizations.of(context).communityAddDate ||
        value == AppLocalizations.of(context).communityAddTime;
    return InkWell(
      borderRadius: BorderRadius.circular(t.radius.card),
      onTap: onTap,
      child: InputDecorator(
        decoration: _decoration(label),
        child: Text(
          value,
          style: t.text.bodyM.copyWith(color: empty ? c.muted : c.ink),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, {String? hint}) {
    final t = context.tokens;
    final c = t.color;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(t.radius.card),
      borderSide: BorderSide(color: c.line),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: c.surface,
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(t.radius.card),
        borderSide: BorderSide(color: c.accent, width: 2),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final l = AppLocalizations.of(context);
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: ScreenTint.card(context),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final time in communityTimes)
              ListTile(
                title: Text(time),
                onTap: () => Navigator.pop(context, time),
              ),
            ListTile(
              title: Text(l.communitySetTime),
              onTap: () => Navigator.pop(context, 'clock'),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    if (chosen == 'clock') {
      final clock = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (clock == null || !mounted) return;
      setState(() => _time = communityClock(context, clock));
      return;
    }
    setState(() => _time = chosen);
  }

  Future<void> _post() async {
    final l = AppLocalizations.of(context);
    final link = _link.text.trim();
    final date = _date;
    final time = _time;
    final type = _type;
    if (_title.text.trim().isEmpty ||
        type == null ||
        date == null ||
        time == null ||
        _place.text.trim().isEmpty) {
      _tell(l.communityRequired);
      return;
    }
    if (link.isNotEmpty &&
        !link.startsWith('https://') &&
        !link.startsWith('http://')) {
      _tell(l.communityLinkBad);
      return;
    }
    setState(() => _busy = true);
    try {
      final country = ref.read(communityCountryProvider);
      final name = ref.read(onboardingProvider).name.trim();
      final where = splitPlace(_place.text, country);
      final device = await ref.read(communityDeviceProvider.future);
      await ref
          .read(communityApiProvider)
          .create(
            CommunityDraft(
              country: country,
              title: _title.text,
              type: type,
              startsOn: date,
              timeLabel: time,
              place: where.place,
              area: where.area,
              about: _about.text,
              link: link.isEmpty ? null : link,
            ),
            device: device,
            poster: name.isEmpty ? l.communitySomeone : name,
          );
      ref.invalidate(communityEventsProvider);
      if (mounted) Navigator.of(context).maybePop();
    } on CommunityException catch (error) {
      final existing = error.existing;
      if (error.duplicate && existing != null) {
        await _alreadyListed(existing);
      } else {
        _tell(l.communityFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _alreadyListed(CommunityEvent existing) async {
    final l = AppLocalizations.of(context);
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.communityDuplicateTitle),
        content: Text(l.communityDuplicateBody(existing.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.communityCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.communityOpenExisting),
          ),
        ],
      ),
    );
    if (open == true && mounted) {
      await context.push('/community/event/${existing.id}');
    }
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: t.text.labelM.copyWith(color: selected ? c.onaccent : c.ink),
          ),
        ),
      ),
    );
  }
}
