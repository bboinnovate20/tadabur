import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/theme.dart';
import '../features/goals/notifications.dart';
import '../features/home/routine_done.dart';
import '../features/home_widgets/home_widgets.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';
import 'theme_providers.dart';

/// Root widget. Routes (onboarding, then the tabs) live in `router.dart`.
class TadabrApp extends ConsumerWidget {
  const TadabrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TadabrTheme.build(
        Brightness.light,
        brand: ref.watch(appThemeProvider).brand,
      ),
      darkTheme: TadabrTheme.build(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      // The floating "Done" for a routine opened from Home's Today list.
      builder: (context, child) => Stack(
        children: [
          child ?? const SizedBox.shrink(),
          const RoutineDoneButton(),
          const NotificationsScheduler(),
          const HomeWidgetsSync(),
        ],
      ),
    );
  }
}
