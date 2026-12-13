import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart' show onboardingProvider;
import 'card_links.dart';
import 'card_screens.dart' show CardItemView;
import 'cards.dart';
import 'routine.dart' show showRoutineSheet;

/// Sends card [id]: stores a copy on the Worker, then opens the share sheet
/// with the link and the code.
Future<void> sendDuaCard(BuildContext context, WidgetRef ref, int id) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  final card = await ref.read(cardProvider(id).future);
  final items = await ref.read(cardItemsProvider(id).future);
  if (card == null || items.isEmpty) return;
  final from = ref.read(onboardingProvider).name.trim();
  try {
    final code = await ref
        .read(cardLinksApiProvider)
        .send(
          device: ref.read(cardDeviceProvider),
          name: card.name,
          from: from,
          items: [for (final i in items) draftOf(i)],
        );
    // Opening one's own link shows this card, not a copy of it.
    ref.read(addedCardCodesProvider.notifier).add(code, id);
    final link = cardLink(code);
    final pretty = prettyCardCode(code);
    await SharePlus.instance.share(
      ShareParams(
        text: from.isEmpty
            ? l.cardSendTextNoName(card.name, link, pretty)
            : l.cardSendText(from, card.name, link, pretty),
        sharePositionOrigin: origin,
      ),
    );
  } on CardLinkException catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          e.error == CardLinkError.limit ? l.cardSendLimit : l.cardSendFailed,
        ),
      ),
    );
  }
}

/// "Add with a code": asks for the code, then opens the card.
Future<void> showAddWithCode(BuildContext context) async {
  final code = await showDialog<String>(
    context: context,
    builder: (_) => const _CodeDialog(),
  );
  if (code != null && context.mounted) unawaited(context.push('/card/$code'));
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _text = TextEditingController();
  String? _code;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.cardAddWithCode),
      content: TextField(
        controller: _text,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(hintText: l.cardCodeHint),
        onChanged: (v) => setState(() => _code = normalCardCode(v)),
        onSubmitted: (_) {
          if (_code != null) Navigator.pop(context, _code);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.scanCancel),
        ),
        TextButton(
          onPressed: _code == null ? null : () => Navigator.pop(context, _code),
          child: Text(l.cardOpenCode),
        ),
      ],
    );
  }
}

/// A card someone sent (from their link or code): who sent it, its items,
/// and "Add to my cards". Added, it becomes the person's own copy, and the
/// routine sheet offers to put it on a goal.
class SentCardScreen extends ConsumerWidget {
  const SentCardScreen({super.key, required this.code});

  /// As it came in the link or was typed.
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final normal = normalCardCode(code);
    final sent = normal == null
        ? const AsyncValue<SentCard>.error(
            CardLinkException(CardLinkError.notFound),
            StackTrace.empty,
          )
        : ref.watch(sentCardProvider(normal));
    final added = normal == null
        ? null
        : ref.watch(addedCardCodesProvider)[normal];
    final card = sent.value;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(backgroundColor: ScreenTint.bg(context)),
      body: switch (sent) {
        AsyncData(value: final card) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              card.from.isEmpty ? l.cardForYou : l.cardSentBy(card.from),
              style: t.text.overline.copyWith(color: c.goldink),
            ),
            const SizedBox(height: 6),
            Text(card.name, style: t.text.displayL.copyWith(color: c.ink)),
            const SizedBox(height: 4),
            Text(
              l.cardItems(card.items.length),
              style: t.text.bodyM.copyWith(color: c.muted),
            ),
            const SizedBox(height: 16),
            for (final i in card.items) ...[
              DecoratedBox(
                decoration: ScreenTint.cardDecoration(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CardItemView(item: i),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
        AsyncError(:final error) => _Message(
          text:
              error is CardLinkException &&
                  error.error == CardLinkError.notFound
              ? l.cardCodeNotFound
              : l.cardOpenFailed,
          retry:
              error is CardLinkException &&
                  error.error == CardLinkError.notFound
              ? null
              : () => ref.invalidate(sentCardProvider(normal!)),
        ),
        _ => const Center(child: CircularProgressIndicator.adaptive()),
      },
      bottomNavigationBar: card == null
          ? null
          : BottomActionBar(
              children: [
                if (added != null)
                  TadabrButton(
                    label: l.cardOpen,
                    kind: TadabrButtonKind.gold,
                    onPressed: () => context.pushReplacement('/cards/$added'),
                  )
                else
                  TadabrButton(
                    label: l.cardAddMine,
                    kind: TadabrButtonKind.gold,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => _add(context, ref, card),
                  ),
              ],
            ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref, SentCard card) async {
    unawaited(HapticFeedback.selectionClick());
    final id = await saveCard(
      ref.read(userDbProvider),
      name: card.name,
      items: card.items,
      fromName: card.from.isEmpty ? null : card.from,
    );
    ref.read(addedCardCodesProvider.notifier).add(card.code, id);
    if (!context.mounted) return;
    final router = GoRouter.of(context);
    unawaited(router.pushReplacement('/cards/$id'));
    // Then: which days, which puts it on a goal.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final at = router.routerDelegate.navigatorKey.currentContext;
    if (at != null && at.mounted) unawaited(showRoutineSheet(at, id));
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.retry});
  final String text;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: t.text.bodyL.copyWith(color: t.color.ink),
            ),
            if (retry != null)
              TextButton(onPressed: retry, child: Text(l.communityRetry)),
          ],
        ),
      ),
    );
  }
}
