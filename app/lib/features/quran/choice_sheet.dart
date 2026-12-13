import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/choices/choices.dart';
import '../../data/packs/pack_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';

/// Picks one of [choices] and closes. A choice that lives in its own pack
/// starts downloading as soon as it is picked.
Future<void> showChoiceSheet(
  BuildContext context, {
  required String title,
  required List<Choice> choices,
  required String selected,
  required String? Function(String id) packOf,
  required ValueChanged<String> onPick,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => _ChoiceSheet(
    title: title,
    choices: choices,
    selected: selected,
    packOf: packOf,
    onPick: onPick,
  ),
);

class _ChoiceSheet extends ConsumerStatefulWidget {
  const _ChoiceSheet({
    required this.title,
    required this.choices,
    required this.selected,
    required this.packOf,
    required this.onPick,
  });
  final String title;
  final List<Choice> choices;
  final String selected;
  final String? Function(String id) packOf;
  final ValueChanged<String> onPick;

  @override
  ConsumerState<_ChoiceSheet> createState() => _ChoiceSheetState();
}

class _ChoiceSheetState extends ConsumerState<_ChoiceSheet> {
  late var _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        8,
        0,
        8,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            widget.title,
            style: t.text.displayM.copyWith(color: c.ink),
          ),
        ),
        for (final ch in widget.choices)
          Builder(
            builder: (context) {
              final pack = widget.packOf(ch.id);
              final state = pack == null ? null : ref.watch(packProvider(pack));
              final picked = ch.id == _selected;
              final Widget? trailing = switch (state) {
                PackDownloading(:final fraction) when picked => SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 2.5,
                    color: c.accent,
                  ),
                ),
                PackFailed() when picked => Icon(
                  Icons.error_outline_rounded,
                  color: c.muted,
                ),
                _ when picked => Icon(Icons.check_rounded, color: c.accent),
                _ => null,
              };
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                selected: picked,
                selectedTileColor: c.accentsoft,
                title: Text(
                  ch.name,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                subtitle: Text(
                  [
                    if (ch.language.isNotEmpty) ch.language,
                    ch.credit,
                    if (state is PackFailed && picked) l.quranTryAgain,
                  ].join(' · '),
                  style: t.text.caption.copyWith(color: c.muted),
                ),
                trailing: trailing,
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (state is PackFailed) {
                    ref.read(packProvider(pack!).notifier).retry();
                  }
                  setState(() => _selected = ch.id);
                  widget.onPick(ch.id);
                  Navigator.of(context).pop();
                },
              );
            },
          ),
      ],
    );
  }
}

/// The trailing mark for a row that opens a choice sheet: the download's
/// progress (or a failure) while [pack] is fetched, else a chevron.
class ChoicePackStatus extends ConsumerWidget {
  const ChoicePackStatus({super.key, required this.pack});
  final String? pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.tokens.color;
    final id = pack;
    return switch (id == null ? null : ref.watch(packProvider(id))) {
      PackDownloading(:final fraction) => SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          value: fraction,
          strokeWidth: 2.5,
          color: c.accent,
        ),
      ),
      PackFailed() => Icon(Icons.error_outline_rounded, color: c.muted),
      _ => Icon(Icons.chevron_right_rounded, color: c.muted),
    };
  }
}
