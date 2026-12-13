# Fix: Tapping the status bar on iPhone doesn't scroll Home to the top

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/statusbar-tap-scroll
- **Needs new dependency**: none

## Why

Tapping the status bar scrolls the page to the top; it's native to iOS and
users expect it. `Scaffold` does it automatically through the
`PrimaryScrollController`, but Home's page uses its own `ScrollController`
(so tapping the Home tab again can scroll it to the top), which silently
breaks the status bar tap.

## Where

All paths are relative to `app/`. Run commands from `app/`.

The custom controller, created in the tab shell and handed to Home's page:

```dart
// lib/app/app_shell.dart:18 — current
class _AppShellState extends State<AppShell> {
  var _index = 0;
  final _homeScroll = ScrollController();
```

```dart
// lib/app/app_shell.dart:54 — current
    return Scaffold(
      backgroundColor: t.color.bg,
      body: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: [
              HomeScreen(controller: _homeScroll),
```

```dart
// lib/app/app_shell.dart:72 — current (end of build)
            child: _TabBar(tabs: tabs, index: _index, onSelect: _select),
          ),
        ],
      ),
    );
  }
}
```

```dart
// lib/features/home/home_screen.dart:79 — current (the scrollable using it)
      child: SingleChildScrollView(
        controller: widget.controller,
```

No `PrimaryScrollController` exists anywhere in `lib/`.

The only other `ScrollController` in the app is a `FixedExtentScrollController`
for a time-picker wheel (`lib/features/onboarding/widgets/pickers.dart:34`);
it is not a page scroll and is out of scope.

## The fix

The article's fix: wrap the `Scaffold` in a `PrimaryScrollController` that
provides the same controller the scrollable uses.

```dart
// lib/app/app_shell.dart — target
    return PrimaryScrollController(
      controller: _homeScroll,
      child: Scaffold(
        backgroundColor: t.color.bg,
        body: Stack(
          children: [
            IndexedStack(
              index: _index,
              children: [
                HomeScreen(controller: _homeScroll),
                // ...the other tabs, unchanged
              ],
            ),
            // ...the Positioned tab bar, unchanged
          ],
        ),
      ),
    );
```

`HomeScreen` keeps passing `controller: _homeScroll` to its scrollable, as the
article requires ("also pass to the scrollable").

## Steps

1. In `lib/app/app_shell.dart` `build`, replace

   ```dart
       return Scaffold(
   ```

   with

   ```dart
       return PrimaryScrollController(
         controller: _homeScroll,
         child: Scaffold(
   ```

   (If the `body:` line has become a conditional such as
   `body: !_ready ? const SizedBox.expand() : Stack(`, that is expected; leave
   it.)

2. In the same `build`, close the new widget: the `Scaffold(` call's closing
   `);` at the end of `build` becomes `),` followed by `);`. Concretely, the
   end of `build` changes from

   ```dart
         ],
       ),
     );
   }
   ```

   to

   ```dart
         ],
       ),
     ),
   );
   }
   ```

3. Run `dart format lib/app/app_shell.dart`. Do NOT run `dart format lib`
   (it rewrites the generated `lib/design_system/tokens.g.dart`).

## Check it

- `dart analyze` exits clean (or `flutter analyze` prints "No issues found!").
- `grep -c "PrimaryScrollController(" lib/app/app_shell.dart` → 1
- `grep -c "controller: _homeScroll" lib/app/app_shell.dart` → 2 (the
  `PrimaryScrollController` and `HomeScreen`).
- `flutter test` passes.

## Don't touch

- `lib/features/home/home_screen.dart`: it must keep using the controller it
  is given.
- The re-tap-to-top logic in `_select` in `lib/app/app_shell.dart`.
- `lib/features/onboarding/widgets/pickers.dart` (wheel controller, not a page).
- No new dependencies.
- No refactors, renames, or cleanups beyond the fix.

## STOP if

- The code at any location in "Where" doesn't match the quoted excerpt
  (the codebase moved on since this plan was written).
- Another tab (Quran, Hadith, Community) now contains a vertical scrollable
  without its own controller: it would also attach to `_homeScroll` and
  Flutter throws "ScrollController attached to multiple scroll views".
  Report this instead of working around it.
- The fix seems to require touching something in "Don't touch".
- A check fails twice.

## When you're done

Tell the developer: on iPhone, tapping the status bar on Home now scrolls it
back to the top, like any native app, and tapping the Home tab again still
does too. Try it on an iOS simulator after scrolling Home down.
