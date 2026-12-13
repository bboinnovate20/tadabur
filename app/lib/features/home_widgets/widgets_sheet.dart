import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../native/android_bridge.dart';
import '../quran/quran_sheet.dart';

/// Adds a widget to the phone's home screen (Android).
Future<void> showWidgetsSheet(BuildContext context) => showQuranSheet<void>(
  context: context,
  title: AppLocalizations.of(context).widgetsTitle,
  action: AppLocalizations.of(context).readerDone,
  builder: (context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    Widget row(IconData icon, String title, String name) => ListTile(
      leading: Icon(icon, color: c.accent),
      title: Text(title, style: t.text.labelL.copyWith(color: c.ink)),
      trailing: FilledButton.tonal(
        onPressed: () {
          HapticFeedback.selectionClick();
          if (AndroidBridge.pinWidget(name)) return;
          // This launcher can't be asked: it has its own widget picker.
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(SnackBar(content: Text(l.widgetsByHand)));
        },
        child: Text(l.widgetsAdd),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row(Icons.task_alt_rounded, l.profileGoals, 'goals'),
        row(Icons.format_quote_rounded, l.hadithOfTheDay, 'hadith'),
        row(Icons.volunteer_activism_rounded, l.duaOfDay, 'dua'),
        const SizedBox(height: 8),
      ],
    );
  },
);
