import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/segmented_control.dart';
import '../../components/tadabr_button.dart';
import '../../components/toggle_row.dart' show TadabrSwitch;
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../quran/widgets/quran_widgets.dart' show tabular;
import 'quran_player.dart';

/// Repeat: which ayat of [surah] play (from–to), how many times each ayah
/// and the whole range play, and, from the ayah-by-ayah screen only
/// ([waqfAllowed]), stopping at waqf signs with each piece repeated. Play
/// starts the range. It opens on what is playing when that is this surah,
/// otherwise on [ayah] alone.
Future<void> showRepeatSheet(
  BuildContext context, {
  required int surah,
  required int ayah,
  bool waqfAllowed = false,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) =>
      _RepeatSheet(surah: surah, ayah: ayah, waqfAllowed: waqfAllowed),
);

class _RepeatSheet extends ConsumerStatefulWidget {
  const _RepeatSheet({
    required this.surah,
    required this.ayah,
    required this.waqfAllowed,
  });
  final int surah, ayah;
  final bool waqfAllowed;

  @override
  ConsumerState<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends ConsumerState<_RepeatSheet> {
  late int _from, _to, _ayahTimes, _rangeTimes, _waqfTimes;
  late bool _waqf;

  @override
  void initState() {
    super.initState();
    final s = ref.read(quranPlayerProvider);
    final here = s != null && s.surah == widget.surah;
    _from = here ? s.from : widget.ayah;
    _to = here ? s.to : widget.ayah;
    _ayahTimes = s?.ayahTimes ?? 1;
    _rangeTimes = s?.rangeTimes ?? 1;
    _waqf = s?.waqf ?? false;
    _waqfTimes = s?.waqfTimes ?? 1;
  }

  void _play() {
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(context).pop();
    unawaited(
      ref
          .read(quranPlayerProvider.notifier)
          .playRange(
            widget.surah,
            RepeatPlan(
              from: _from,
              to: _to,
              ayahTimes: _ayahTimes,
              rangeTimes: _rangeTimes,
              waqf: _waqf,
              waqfTimes: _waqfTimes,
            ),
            waqfAllowed: widget.waqfAllowed,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value;
    if (surahs == null) return const SizedBox.shrink();
    final s = surahs[widget.surah - 1];
    final count = s.ayahCount;
    final one = _from == _to;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  s.nameTranslit,
                  style: t.text.displayM.copyWith(color: c.ink),
                ),
              ),
              Text(
                one ? l.repeatOneAyah(_from) : l.repeatAyahRange(_from, _to),
                style: t.text.labelL.copyWith(
                  color: c.accent,
                  fontFeatures: tabular,
                ),
              ),
            ],
          ),
          // From and to: a step at a time, or slide.
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: _Stepper(
                  label: l.repeatFrom,
                  value: _from,
                  min: 1,
                  max: _to,
                  onChanged: (v) => setState(() => _from = v),
                ),
              ),
              Expanded(
                child: _Stepper(
                  label: l.repeatTo,
                  value: _to,
                  min: _from,
                  max: count,
                  onChanged: (v) => setState(() => _to = v),
                ),
              ),
            ],
          ),
          if (count > 1)
            RangeSlider(
              values: RangeValues(_from.toDouble(), _to.toDouble()),
              min: 1,
              max: count.toDouble(),
              divisions: count - 1,
              labels: RangeLabels('$_from', '$_to'),
              onChanged: (v) => setState(() {
                _from = v.start.round();
                _to = v.end.round();
              }),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Quick(
                label: l.repeatThisAyah,
                on: one && _from == widget.ayah,
                onTap: () => setState(() => _from = _to = widget.ayah),
              ),
              _Quick(
                label: l.repeatWholeSurah,
                on: _from == 1 && _to == count,
                onTap: () => setState(() {
                  _from = 1;
                  _to = count;
                }),
              ),
            ],
          ),
          Divider(height: 1, color: c.line),
          _Times(
            label: l.repeatEachAyah,
            value: _ayahTimes,
            onChanged: (v) => setState(() => _ayahTimes = v),
          ),
          if (!one)
            _Times(
              label: l.repeatRange,
              value: _rangeTimes,
              onChanged: (v) => setState(() => _rangeTimes = v),
            ),
          if (widget.waqfAllowed) ...[
            MergeSemantics(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _waqf = !_waqf),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.repeatWaqf,
                        style: t.text.labelL.copyWith(color: c.ink),
                      ),
                    ),
                    TadabrSwitch(
                      value: _waqf,
                      onChanged: (v) => setState(() => _waqf = v),
                    ),
                  ],
                ),
              ),
            ),
            if (_waqf)
              _Times(
                label: l.repeatEachWaqf,
                value: _waqfTimes,
                onChanged: (v) => setState(() => _waqfTimes = v),
              ),
          ],
          const SizedBox(height: 2),
          TadabrButton(
            label: l.readerPlay,
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed: _play,
          ),
        ],
      ),
    );
  }
}

/// "From 2  − +".
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });
  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      padding: const EdgeInsets.only(left: 14),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: t.text.caption.copyWith(color: c.muted)),
                Text(
                  '$value',
                  style: t.text.labelL.copyWith(
                    color: c.ink,
                    fontFeatures: tabular,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '$label −',
            icon: const Icon(Icons.remove_rounded, size: 18),
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          IconButton(
            tooltip: '$label +',
            icon: const Icon(Icons.add_rounded, size: 18),
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

/// A preset range ("This ayah", "Whole surah").
class _Quick extends StatelessWidget {
  const _Quick({required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return ChoiceChip(
      label: Text(label),
      selected: on,
      showCheckmark: false,
      selectedColor: c.accentsoft,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        onTap();
      },
    );
  }
}

/// A label and 1× · 2× · 3× · ∞.
class _Times extends StatelessWidget {
  const _Times({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(label, style: t.text.labelL.copyWith(color: t.color.ink)),
        ),
        SizedBox(
          width: 196,
          child: SegmentedControl<int>(
            compact: true,
            segments: [
              for (final n in repeatTimes)
                (value: n, label: n == 0 ? '∞' : l.repeatTimes(n)),
            ],
            selected: value,
            onChanged: (n) {
              HapticFeedback.selectionClick();
              onChanged(n);
            },
          ),
        ),
      ],
    );
  }
}
