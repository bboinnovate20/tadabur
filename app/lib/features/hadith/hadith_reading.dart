import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/hadith/hadith_providers.dart';
import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../home/home_state.dart';

/// Which hadith were read, and on which day: kept with the goal ticks (so it
/// syncs with them) as `read:<book>:<hadith id>`. The look-backs count the
/// books read most from it.
const hadithReadPrefix = 'read:';

/// A hadith counts as read after this long on screen.
const hadithReadAfter = Duration(seconds: 6);

/// The book of a tick written by [logHadithRead], or null for other ticks.
String? bookOfRead(String goal) {
  if (!goal.startsWith(hadithReadPrefix)) return null;
  final end = goal.lastIndexOf(':');
  return end <= hadithReadPrefix.length
      ? null
      : goal.substring(hadithReadPrefix.length, end);
}

/// Marks [h] read on [day]; once a day each, however often it is opened.
Future<void> logHadithRead(UserDb db, HadithData h, DateTime day) => db
    .into(db.goalTicks)
    .insert(
      GoalTicksCompanion.insert(
        day: dayKey(dayOf(day)),
        goal: '$hadithReadPrefix${h.bookId}:${h.hadithId}',
        count: 1,
      ),
      mode: InsertMode.insertOrIgnore,
    );

/// Logs [hadith] once [child] has been at the middle of the screen, on the
/// top route, for [hadithReadAfter].
class HadithReadMarker extends ConsumerStatefulWidget {
  const HadithReadMarker({
    super.key,
    required this.hadith,
    required this.child,
  });
  final HadithData hadith;
  final Widget child;

  @override
  ConsumerState<HadithReadMarker> createState() => _HadithReadMarkerState();
}

class _HadithReadMarkerState extends ConsumerState<HadithReadMarker> {
  static const _step = Duration(seconds: 2);
  Timer? _timer;
  var _seen = Duration.zero;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_step, (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _check() {
    if (!mounted || !_reading()) return;
    _seen += _step;
    if (_seen < hadithReadAfter) return;
    _timer?.cancel();
    logHadithRead(
      ref.read(userDbProvider),
      widget.hadith,
      ref.read(clockProvider)(),
    );
  }

  bool _reading() {
    final phase = WidgetsBinding.instance.lifecycleState;
    if (phase != null && phase != AppLifecycleState.resumed) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    final middle = MediaQuery.sizeOf(context).height / 2;
    return top <= middle && top + box.size.height >= middle;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
