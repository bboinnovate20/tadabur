# Fix: Home's icons pop in a few frames late

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/precache-icons
- **Needs new dependency**: none (`flutter_svg` is already in `pubspec.yaml`)

## Why

Flutter loads an image into memory the first time a widget asks for it, and
decoding takes time, so images are painted a few frames late. On Home every
icon (the six feature icons, the four tab bar icons, the streak icon and the
guide avatar) is asked for in the very first frame, so they visibly pop in
after the cards. Preload them before Home is shown so they're ready when
painted.

Onboarding already preloads its own images
(`lib/features/onboarding/onboarding_flow.dart`); Home's images in
`assets/home/` are not preloaded anywhere.

## Where

All paths are relative to `app/`. Run commands from `app/`.

```dart
// lib/app/app_shell.dart:18 — current
class _AppShellState extends State<AppShell> {
  var _index = 0;
  final _homeScroll = ScrollController();

  @override
  void dispose() {
    _homeScroll.dispose();
    super.dispose();
  }
```

```dart
// lib/app/app_shell.dart:54 — current (the body is shown immediately)
    return Scaffold(
      backgroundColor: t.color.bg,
      body: Stack(
        children: [
          IndexedStack(
```

The images shown on first paint (each a plain `Image.asset`, none preloaded):

```dart
// lib/app/app_shell.dart:138 — tab bar icons
                        Image.asset(
                          'assets/home/${tabs[i].$1}.png',
```

```dart
// lib/features/home/home_screen.dart:168 — guide avatar
            child: Image.asset(
              'assets/home/guide_avatar.png',
```

```dart
// lib/features/home/home_screen.dart:216 — feature icons
                    Image.asset(
                      'assets/home/$icon.png',
```

```dart
// lib/features/home/home_screen.dart:504 — streak icon
                child: Image.asset(
                  'assets/home/streak.png',
```

## The fix

The article's helper, adapted to this codebase (it imports
`package:material_ui/material_ui.dart`, never `package:flutter/material.dart`):

```dart
// lib/components/precache_assets.dart — new file
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Decodes asset images (PNG/JPG through [precacheImage], SVG through
/// flutter_svg's cache) ahead of time, so they are ready on first paint.
Future<void> precacheAssets({
  required BuildContext context,
  required List<String> paths,
}) async {
  for (final path in paths) {
    if (path.endsWith('.svg')) {
      final loader = SvgAssetLoader(path);
      await svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    } else {
      await precacheImage(AssetImage(path), context);
    }
  }
}
```

The article preloads during the splash screen and waits for the images the
user sees as soon as the app opens. This app has no Flutter splash screen;
`AppShell` is the first screen after onboarding, so `AppShell` acts as the
splash: it shows only its background colour until Home's images are decoded,
then shows the tabs. A 400 ms cap means a slow device never waits longer.

## Steps

1. Create `lib/components/precache_assets.dart` with exactly the code in
   "The fix".

2. In `lib/app/app_shell.dart`, add the import (keep the relative imports
   sorted alphabetically; it goes right after `import '../components/motion.dart';`):

   ```dart
   import '../components/precache_assets.dart';
   ```

3. In `lib/app/app_shell.dart`, replace the state fields and `dispose`
   (quoted in "Where" at line 18) with:

   ```dart
   class _AppShellState extends State<AppShell> {
     var _index = 0;
     final _homeScroll = ScrollController();

     /// Home's images: all of them are on screen in Home's first frame.
     static const _homeImages = [
       'assets/home/guide_avatar.png',
       'assets/home/duas.png',
       'assets/home/qibla.png',
       'assets/home/tasbih.png',
       'assets/home/journal.png',
       'assets/home/memorise.png',
       'assets/home/prayer_times.png',
       'assets/home/streak.png',
       'assets/home/tab_home.png',
       'assets/home/tab_quran.png',
       'assets/home/tab_hadith.png',
       'assets/home/tab_community.png',
     ];

     /// False until Home's images are decoded (at most 400 ms).
     bool _ready = false;
     bool _preloading = false;

     @override
     void didChangeDependencies() {
       super.didChangeDependencies();
       if (_preloading) return;
       _preloading = true;
       precacheAssets(context: context, paths: _homeImages)
           .timeout(const Duration(milliseconds: 400), onTimeout: () {})
           .whenComplete(() {
             if (mounted) setState(() => _ready = true);
           });
     }

     @override
     void dispose() {
       _homeScroll.dispose();
       super.dispose();
     }
   ```

4. In `lib/app/app_shell.dart` `build`, change only the `body:` line so the
   tabs appear once the images are ready. Replace

   ```dart
         body: Stack(
   ```

   with

   ```dart
         body: !_ready
             ? const SizedBox.expand()
             : Stack(
   ```

   No other bracket changes: the existing `Stack(...)` becomes the second
   branch of the conditional and keeps its own closing `),`. Step 5 re-indents.

   (If the `Scaffold` is already wrapped in a `PrimaryScrollController`, that
   is expected; leave it as is.)

5. Run `dart format lib/components/precache_assets.dart lib/app/app_shell.dart`.
   Do NOT run `dart format lib` (it rewrites the generated
   `lib/design_system/tokens.g.dart`).

## Check it

- `dart analyze` exits clean (or `flutter analyze` prints "No issues found!").
- `grep -c "precacheAssets(" lib/app/app_shell.dart` → 1
- `grep -c "'assets/home/[a-z_]*\.png'," lib/app/app_shell.dart` → 12
- `grep -c "precacheImage" lib/components/precache_assets.dart` → 1
- `grep -c "_ready" lib/app/app_shell.dart` → 3
- `flutter test` passes (the widget tests pump for 2 s after start-up, which
  covers the 400 ms cap).

## Don't touch

- `lib/features/onboarding/onboarding_flow.dart`: it already preloads the
  onboarding images its own way; leave it.
- The `Image.asset` calls in `home_screen.dart` and the tab bar: preloading
  doesn't change how images are drawn.
- `lib/design_system/tokens.g.dart` (generated).
- No new dependencies.
- No refactors, renames, or cleanups beyond the fix.

## STOP if

- The code at any location in "Where" doesn't match the quoted excerpt
  (the codebase moved on since this plan was written).
- A file listed in `_homeImages` doesn't exist in `assets/home/`.
- The fix seems to require touching something in "Don't touch".
- A check fails twice.

## When you're done

Tell the developer: Home's icons are now decoded before Home appears, so the
feature icons, tab bar and streak icon show up together with the cards instead
of a frame or two late. Open the app after onboarding (or cold-start it) to
see Home appear complete.
