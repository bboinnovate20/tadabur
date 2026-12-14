import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/scan/recitation.dart';
import 'package:tadabr/features/scan/record_pill.dart';
import 'package:tadabr/features/scan/scan_screen.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

class _Scan extends RecitationScan {
  static var starts = 0;

  @override
  Future<void> start() async => starts++;
}

void main() {
  testWidgets('tapping record while the microphone starts opens one take', (
    tester,
  ) async {
    _Scan.starts = 0;
    final microphone = Completer<void>();
    var recordings = 0;
    const channel = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'hasPermission') return true;
      if (call.method == 'startStream') {
        recordings++;
        await microphone.future;
      }
      return null;
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recitationProvider.overrideWith(_Scan.new)],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ScanView(onClose: () {})),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(recordings, 1);

    await tester.tap(find.byType(RecordPill));
    // The recorder queues calls: a second start would run only now.
    microphone.complete();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(_Scan.starts, 1);
    expect(recordings, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
