# Fix: Very large system text can break layouts

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/text-scale-factor
- **Needs new dependency**: none

## Why

Some users increase their device's text size for accessibility, and at high
scales layouts overflow and break. Nothing in this app limits the text scale,
so every screen gets the full system scale (up to 2x and beyond on some
phones). The article's fix keeps the user's preference but caps it at x1.1
app-wide.

## Where

All paths are relative to `app/`. Run commands from `app/`.

No `textScaler` or `textScaleFactor` appears anywhere in `lib/`. The single
place to apply it is `MaterialApp`:

```dart
// lib/app/app.dart:17 — current
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TadabrTheme.build(Brightness.light),
      darkTheme: TadabrTheme.build(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      home: ref.watch(onboardingProvider.select((a) => a.completed))
          ? const AppShell()
          : const OnboardingFlow(),
    );
```

## The fix

The article's fix, applied as-is: override `MediaQuery.textScaler` in
`MaterialApp.builder`, clamped to a maximum of 1.1.

```dart
// lib/app/app.dart — target (only the new builder argument shown in context)
      themeMode: ref.watch(themeModeProvider),
      // Respects larger system text, up to x1.1, so layouts don't break.
      builder: (context, child) {
        final mediaQueryData = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQueryData.copyWith(
            textScaler: mediaQueryData.textScaler.clamp(maxScaleFactor: 1.1),
          ),
          child: child!,
        );
      },
      home: ref.watch(onboardingProvider.select((a) => a.completed))
```

## Steps

1. In `lib/app/app.dart`, insert the `builder:` argument (comment included)
   exactly as shown in "The fix", between the `themeMode:` line and the
   `home:` line. Nothing else in the file changes.

   (If `MaterialApp` already has a `scrollBehavior:` argument, that is
   expected; leave it.)

2. Run `dart format lib/app/app.dart`. Do NOT run `dart format lib` (it
   rewrites the generated `lib/design_system/tokens.g.dart`).

3. Run the app at the capped scale to confirm nothing breaks: on the Android
   emulator `emulator-5554` (never another device without asking), set the
   largest font size in Settings > Display > Font size, then open the app and
   look at onboarding and Home. Every screen should lay out without yellow-
   and-black overflow stripes.

## Check it

- `dart analyze` exits clean (or `flutter analyze` prints "No issues found!").
- `grep -c "maxScaleFactor: 1.1" lib/app/app.dart` → 1
- `grep -c "builder: (context, child)" lib/app/app.dart` → 1
- `flutter test` passes. (The tests that pump at 2x text still pass; with the
  cap they now render at x1.1.)

## Don't touch

- The tests that set `textScaleFactorTestValue = 2`
  (`test/features/onboarding/onboarding_test.dart`,
  `test/features/home/home_test.dart`): leave them as they are.
- Individual `Text` widgets: no per-widget `textScaler`.
- No new dependencies.
- No refactors, renames, or cleanups beyond the fix.

## STOP if

- The code at any location in "Where" doesn't match the quoted excerpt
  (the codebase moved on since this plan was written).
- `MaterialApp` already has a `builder:` argument.
- Any screen overflows at x1.1 in step 3: report which one instead of
  lowering the cap.
- The fix seems to require touching something in "Don't touch".
- A check fails twice.

## When you're done

Tell the developer: the app still follows larger system text but stops at
x1.1, so no screen breaks for people with very large text settings. Set the
phone's font size to the largest and open Home to see it.
