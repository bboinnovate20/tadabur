import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/tadabr_button.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import 'daily_duas.dart';

/// Hisn al-Muslim's duas that fit any time of any day (forgiveness, ease,
/// knowledge, trust, worry), by their number in it. The ones tied to an
/// occasion (travel, funerals, meals, the morning only…) are left out.
const duasForAnyDay = [
  '79', '59', '84', '88', '120', '57', '83', '139', '91', //
  '136', '61', '121', '86', '123', '98', '85', '60', '96',
  '87', '124', '82', '58', '128', '95', '64', '125',
];

/// The dua of [day]: one a day in turn, the same on Home and the widget.
String duaOfDay(DateTime day) =>
    duasForAnyDay[dayNumber(day) % duasForAnyDay.length];

/// Whether the dua of the day opens by itself (off in most widget tests).
final duaOfDayOpensProvider = Provider<bool>((_) => true);

const _shownKey = 'dua.day.shown';

/// The first time Home is on top each day: the day's dua, until Bismillah.
/// Returns false when it wasn't shown (already today, or no hadith yet).
Future<bool> showDuaOfDayOnce(BuildContext context, WidgetRef ref) async {
  if (!ref.read(duaOfDayOpensProvider)) return false;
  if (ref.read(hadithDbProvider) == null) return false;
  final prefs = ref.read(sharedPreferencesProvider);
  final today = dayOf(ref.read(clockProvider)());
  if (prefs.getString(_shownKey) == dayKey(today)) return false;
  final n = duaOfDay(today);
  final dua = await ref.read(dailyDuaProvider(n).future);
  if (dua == null || !context.mounted) return false;
  await prefs.setString(_shownKey, dayKey(today));
  if (!context.mounted) return false;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => DuaOfDayCard(dua: dua),
    transitionBuilder: (_, a, _, child) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
  return true;
}

/// A tall card: the night sky, the dua in Arabic, how it is said, what it
/// means and where it is from, with Bismillah under it.
class DuaOfDayCard extends StatelessWidget {
  const DuaOfDayCard({super.key, required this.dua});
  final DailyDuaData dua;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Material(
              color: c.bg,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 128,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ColoredBox(color: Color(0xFF1A2556)),
                        SvgPicture.asset(
                          'assets/share/bg_night_sky.svg',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          excludeFromSemantics: true,
                        ),
                        Center(
                          child: Text(
                            l.duaOfDay,
                            style: t.text.displayM.copyWith(
                              color: const Color(0xFFF3ECDB),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          DailyArabic(n: dua.n, fontSize: 24),
                          if (dua.translit.isNotEmpty)
                            Text(
                              dua.translit,
                              style: t.text.bodyM.copyWith(
                                color: c.muted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          Text(
                            dua.translation,
                            style: t.text.bodyL.copyWith(color: c.ink),
                          ),
                          Text(
                            l.dailyCredit,
                            style: t.text.caption.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: TadabrButton(
                      label: l.duaBismillah,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
