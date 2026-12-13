# Fix: Long pages give no sense of where you are or how much is left

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/scrollbars
- **Needs new dependency**: none

## Why

A scrollbar shows the user where they are in the list and how much is left.
On phones Flutter shows none by default, so Home and the scrolling onboarding
screens give no hint of their length. The article's app-wide fix adds a
scrollbar to every vertical scrollable at once, without clashing with the
scrollbar Flutter already adds on desktop.

## Where

All paths are relative to `app/`. Run commands from `app/`.

Every vertical scrollable in the app has no scrollbar, and nothing sets an
app-wide `scrollBehavior`:

```dart
// lib/features/home/home_screen.dart:79 — current (Home page)
      child: SingleChildScrollView(
        controller: widget.controller,
```

```dart
// lib/features/onboarding/widgets/onboarding_frame.dart:352 — current
                  ? SingleChildScrollView(
```

```dart
// lib/features/onboarding/widgets/onboarding_frame.dart:362 — current
                      builder: (context, box) => SingleChildScrollView(
```

```dart
// lib/features/onboarding/screens/welcome_and_name.dart:30 — current
              child: SingleChildScrollView(
```

```dart
// lib/features/onboarding/screens/intention_and_all_set.dart:111 — current
                              child: SingleChildScrollView(
```

```dart
// lib/features/onboarding/screens/intention_and_all_set.dart:294 — current
                  child: SingleChildScrollView(
```

```dart
// lib/app/debug/design_system_screen.dart:71 — current (debug only)
        child: ListView(
```

```dart
// lib/app/debug/mushaf_debug_screen.dart:40 — current (debug only)
        child: ListView(
```

The single place that fixes all of them, `MaterialApp` in `lib/app/app.dart`:

```dart
// lib/app/app.dart:17 — current
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
```

There is one horizontal scrollable, the Home features row
(`lib/features/home/home_screen.dart:203`, `scrollDirection: Axis.horizontal`).
It has an edge fade to show it scrolls and must NOT get a scrollbar.

## The fix

The article's "Automatic" approach: override `MaterialApp.scrollBehavior`
with a behaviour whose `buildScrollbar` wraps the scrollable in a
`Scrollbar`. One adaptation: this finding is about vertical scrollables, so
horizontal ones are returned unchanged (keeps the features row clean).

```dart
// lib/app/scroll_behavior.dart — new file
import 'package:material_ui/material_ui.dart';

/// Shows a scrollbar on every vertical scrollable, on all platforms.
/// Replaces the default behaviour (which only adds one on desktop), so the
/// two never stack. Horizontal scrollables stay without one.
class AlwaysScrollbarBehavior extends MaterialScrollBehavior {
  const AlwaysScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) == Axis.horizontal) {
      return child;
    }
    return Scrollbar(controller: details.controller, child: child);
  }
}
```

```dart
// lib/app/app.dart — target
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AlwaysScrollbarBehavior(),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
```

Widgets like `PageView`, `ListWheelScrollView` (the onboarding time and
minute wheels in `lib/features/onboarding/widgets/pickers.dart`) and
single-line text fields drop the scrollbar themselves; nothing to do there.

## Steps

1. Create `lib/app/scroll_behavior.dart` with exactly the code in "The fix".
   It imports `package:material_ui/material_ui.dart`; never import
   `package:flutter/material.dart` in this project.

2. In `lib/app/app.dart`, add the import in the relative-import block, kept
   in alphabetical order (after `import 'app_shell.dart';`, before
   `import 'theme_providers.dart';`):

   ```dart
   import 'scroll_behavior.dart';
   ```

3. In `lib/app/app.dart`, add one line to `MaterialApp`, right after
   `debugShowCheckedModeBanner: false,`:

   ```dart
         scrollBehavior: const AlwaysScrollbarBehavior(),
   ```

   (If `MaterialApp` already has a `builder:` argument, that is expected;
   leave it.)

4. Run `dart format lib/app/app.dart lib/app/scroll_behavior.dart`. Do NOT
   run `dart format lib` (it rewrites the generated
   `lib/design_system/tokens.g.dart`).

## Check it

- `dart analyze` exits clean (or `flutter analyze` prints "No issues found!").
- `grep -c "scrollBehavior: const AlwaysScrollbarBehavior()" lib/app/app.dart` → 1
- `grep -c "Axis.horizontal" lib/app/scroll_behavior.dart` → 1
- `flutter test` passes.

## Don't touch

- The individual scrollables listed in "Where": the app-wide behaviour
  covers them. Wrapping any of them in `Scrollbar` as well would draw two
  scrollbars.
- `lib/features/home/home_screen.dart`: the features row and its fade stay
  as they are.
- `lib/features/onboarding/widgets/pickers.dart` (the wheels).
- No new dependencies.
- No refactors, renames, or cleanups beyond the fix.

## STOP if

- The code at any location in "Where" doesn't match the quoted excerpt
  (the codebase moved on since this plan was written).
- `MaterialApp` already has a `scrollBehavior:` argument.
- A scrollbar shows up on the Home features row when you run the app.
- The fix seems to require touching something in "Don't touch".
- A check fails twice.

## When you're done

Tell the developer: every vertical page now shows a thin scrollbar while it
scrolls, so people can see where they are and how much is left; horizontal
rows stay clean. Scroll Home to see it.
