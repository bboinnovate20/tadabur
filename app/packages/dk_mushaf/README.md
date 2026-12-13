# dk_mushaf

Draws justified, tajweed-coloured Madinah mushaf pages in Flutter. DigitalKhatt's HarfBuzz fork shapes each line (kashida justification through the font's `JTST` table, tajweed colours through its `tjwd` feature), and Dart paints the glyph outlines.

- **Native code:** `third_party/harfbuzz` (fork at `f639280`, see `VENDORED.md`) + `src/dk_mushaf.cc`, compiled by `hook/build.dart` with `native_toolchain_c`. No CMake, no Gradle changes.
- **Bindings:** `lib/dk_mushaf_bindings_generated.dart`, from `src/dk_mushaf.h`. Regenerate with `dart run ffigen --config ffigen.yaml`.
- **Dart API:** `DkShaper.load()` → `shapeLine()` / `glyphPath()`; `MushafPagePainter` for a whole page.
- **Licences:** see `LICENSE`.

```bash
flutter test   # builds the library for the host, then checks shaping and page 293 against the spike render
```

The engine keeps one font for the process and is not thread-safe; use it from the UI isolate.
