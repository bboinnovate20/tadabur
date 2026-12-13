import 'dart:io' show Platform;

import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';

/// The app's own Kotlin (android/…/AppBridge.kt), called over JNI: reminders
/// that can cover the lock screen, and the home-screen widgets. Only on
/// Android: check [available] first.
abstract final class AndroidBridge {
  static bool get available => Platform.isAndroid;

  static const _context = 'Landroid/content/Context;';
  static const _string = 'Ljava/lang/String;';
  static final _class = JClass.forName('com/tadaburr/app/AppBridge');

  static void setReminders(String json) => _send('setReminders', json);
  static void setWidgets(String json) => _send('setWidgets', json);

  static bool canFullScreen() => _ask('canFullScreen');
  static void openFullScreenSettings() => _open('openFullScreenSettings');

  static bool canExact() => _ask('canExact');
  static void openExactSettings() => _open('openExactSettings');

  /// Asks the launcher to place a widget (`goals`, `hadith`, `dua`); false
  /// when this launcher can't.
  static bool pinWidget(String name) {
    final arg = name.toJString();
    try {
      return _class
          .staticMethodId('pinWidget', '($_context$_string)Z')
          .call(_class, jboolean.type, [androidApplicationContext, arg]);
    } finally {
      arg.release();
    }
  }

  static void _send(String method, String json) {
    final arg = json.toJString();
    try {
      _class
          .staticMethodId(method, '($_context$_string)V')
          .call(_class, jvoid.type, [androidApplicationContext, arg]);
    } finally {
      arg.release();
    }
  }

  static bool _ask(String method) => _class
      .staticMethodId(method, '($_context)Z')
      .call(_class, jboolean.type, [androidApplicationContext]);

  static void _open(String method) => _class
      .staticMethodId(method, '($_context)V')
      .call(_class, jvoid.type, [androidApplicationContext]);
}
