# Vendored: DigitalKhatt's HarfBuzz fork

- Repo: https://github.com/DigitalKhatt/harfbuzz (`justification` branch)
- Commit: `f639280b87e3ad3f8aa80f7ec84373e70639008a` ("Bug fixes", Feb 2024)
- Taken with `git archive f639280 src COPYING AUTHORS README.md`. Build scripts (meson, Makefiles, Python, Ragel sources) were removed; nothing else was changed.
- Licence: HarfBuzz "Old MIT" licence, see `COPYING`. `src/ms-use/COPYING` covers the Microsoft USE data files.
- Built as a single translation unit (`src/harfbuzz.cc`) by `hook/build.dart`.

Why this commit: it is the engine that matches the `JTST` table in `digitalkhatt.otf` from `DigitalKhatt/mushaf-android` (see `notes/mushaf-font.md`).
