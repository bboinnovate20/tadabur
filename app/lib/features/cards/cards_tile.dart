import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import 'cards.dart';

/// "Dua cards" on the Routine tab: a gold card with the number of cards, an
/// arrow in a soft circle and arabesque leaves in its corner.
class DuaCardsTile extends ConsumerWidget {
  const DuaCardsTile({super.key});

  static const _ink = Color(0xFF1C1A33);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final n = ref.watch(cardsProvider).value?.length ?? 0;
    final radius = BorderRadius.circular(28);
    return Semantics(
      button: true,
      label: n == 0
          ? '${l.cardsTitle}, ${l.cardsCount(n)}'
          : '${l.cardsTitle}, $n ${l.cardsCount(n)}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: c.gold.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.goldhi, c.gold],
              ),
            ),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                context.push('/cards');
              },
              child: SizedBox(
                height: 150,
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: -6,
                      bottom: -10,
                      child: SvgPicture.asset(
                        'assets/patterns/arabesque.svg',
                        width: 130,
                        colorFilter: ColorFilter.mode(
                          Colors.white.withValues(alpha: 0.38),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 22, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.cardsTitle,
                                  style: t.text.displayM.copyWith(color: _ink),
                                ),
                              ),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.4),
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                  color: _ink,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            n == 0 ? '+' : '$n',
                            style: t.text.displayL.copyWith(
                              color: _ink,
                              fontSize: 52,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l.cardsCount(n),
                            style: t.text.labelM.copyWith(
                              color: _ink.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
