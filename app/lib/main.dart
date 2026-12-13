import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/licenses.dart';
import 'features/onboarding/name_meaning/name_meanings.dart';
import 'features/onboarding/onboarding_state.dart';
import 'features/scan/recitation.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase: only for Google sign-in (the data syncs to our own Worker).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  registerBundledLicences();
  final prefs = await SharedPreferences.getInstance();
  // Reviewed name meanings (onboarding 02b); names not on it skip the screen.
  final names = NameDirectory(
    ReviewedName.parse(
      jsonDecode(await rootBundle.loadString('assets/fixtures/names.json'))
          as Map<String, dynamic>,
    ),
  );
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        nameDirectoryProvider.overrideWithValue(names),
      ],
      child: const TadabrApp(),
    ),
  );
  // Scan's recitation model (Quran Lab, about 56 MB once), ahead of use.
  unawaited(prefetchRecitationModel());
}
