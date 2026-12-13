"""Writes small test packs from the real catalog packs (nothing typed by hand).

    python3 -I tool/gen_test_packs.py      (run from app/, after `catalog.build`)

- test/fixtures/packs/quran-v1.sqlite: every surah row; ayat, translation and
  recitation for Al-Fatihah (1) and Al-Kahf 18:1-20; the first ayah of each juz
  and page those ayat start.
- test/fixtures/packs/tafsir-ibn-kathir-en.sqlite: the Ibn Kathir passages that
  cover those ayat.
- test/fixtures/packs/hadith-sunnah-v1.sqlite: al-Adab al-Mufrad's first three
  books and an-Nawawi's Forty, the duas found only in them, every label, and the
  first two occasions of Hisn al-Muslim.
All keep the real schema and PRAGMA user_version.
"""
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIST = ROOT / "catalog" / "dist"
OUT = ROOT / "app" / "test" / "fixtures" / "packs"
KEEP = "(surah = 1 OR (surah = 18 AND ayah <= 20))"


def copy(src_path: Path, dst_path: Path, tables: dict[str, str], skip: set[str] = frozenset()) -> None:
    dst_path.unlink(missing_ok=True)
    src = sqlite3.connect(f"file:{src_path}?mode=ro", uri=True)
    dst = sqlite3.connect(dst_path)
    for name, sql in src.execute(
        "SELECT name, sql FROM sqlite_master WHERE type IN ('table', 'index') AND sql IS NOT NULL"
    ):
        if name in skip or name.startswith(tuple(f"{t}_" for t in skip)):
            continue
        dst.execute(sql)
    for table, where in tables.items():
        rows = src.execute(f"SELECT * FROM {table} WHERE {where}").fetchall()  # noqa: S608
        if rows:
            marks = ",".join("?" * len(rows[0]))
            dst.executemany(f"INSERT INTO {table} VALUES ({marks})", rows)  # noqa: S608
    (version,) = src.execute("PRAGMA user_version").fetchone()
    dst.execute(f"PRAGMA user_version = {version}")
    dst.commit()
    dst.execute("VACUUM")
    dst.close()


def make_hadith(src_path: Path, dst_path: Path) -> None:
    """A small hadith pack; its word index is rebuilt (the real one is contentless)."""
    sys.path.insert(0, str(ROOT / "catalog"))
    from catalog.duas.arabic import plain  # noqa: PLC0415

    kept = "(book_id = 'nawawi40' OR (book_id = 'adab' AND chapter_id <= 3))"
    hadith = f"hadith_id IN (SELECT hadith_id FROM hadith WHERE {kept})"
    duas = (
        "dua_id IN (SELECT dua_id FROM dua_source GROUP BY dua_id HAVING "
        f"SUM(hadith_id IN (SELECT hadith_id FROM hadith WHERE {kept})) = COUNT(*))"
    )
    occasions = "occasion_id IN (SELECT occasion_id FROM daily_occasion WHERE ord < 2)"
    copy(
        src_path,
        dst_path,
        {
            "pack_meta": "1",
            "source": "1",
            "book": "book_id IN ('adab', 'nawawi40')",
            "chapter": kept,
            "hadith": kept,
            "dua_label": "1",
            "dua": duas,
            "dua_source": duas,
            "dua_has": duas,
            "daily_occasion": "ord < 2",
            "daily_dua": occasions,
            "daily_part": f"n IN (SELECT n FROM daily_dua WHERE {occasions})",
            "dua_daily": f"{duas} AND n IN (SELECT n FROM daily_dua WHERE {occasions})",
        },
        skip={"hadith_fts"},
    )
    src = sqlite3.connect(f"file:{src_path}?mode=ro", uri=True)
    dst = sqlite3.connect(dst_path)
    (sql,) = src.execute("SELECT sql FROM sqlite_master WHERE name = 'hadith_fts'").fetchone()
    dst.execute(sql)
    for hid, ar, narrator, en in dst.execute(
        "SELECT hadith_id, arabic, narrator_en, text_en FROM hadith"
    ).fetchall():
        dst.execute(
            "INSERT INTO hadith_fts (rowid, ar, en) VALUES (?,?,?)",
            (hid, plain(ar), f"{narrator} {en}"),
        )
    dst.execute("UPDATE book SET hadith_count = (SELECT count(*) FROM hadith h WHERE h.book_id = book.book_id)")
    dst.commit()
    dst.execute("VACUUM")
    dst.close()


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    ids = f"ayah_id IN (SELECT ayah_id FROM ayah WHERE {KEEP})"
    copy(
        DIST / "quran-v1.sqlite",
        OUT / "quran-v1.sqlite",
        {
            "pack_meta": "1",
            "source": "1",
            "surah": "1",
            "script": "1",
            "font": "1",
            "ayah": KEEP,
            "ayah_text": ids,
            "tajweed_rule": "1",
            "tajweed": ids,
            "translation": ids,
            "recitation": ids,
            "mushaf": "1",
            "mushaf_ayah": ids,
            "mushaf_word": ids,
            "mushaf_line": "mushaf_id = 'dk-1441' AND page IN "
            "(SELECT page FROM mushaf_ayah WHERE " + ids + ")",
        },
    )
    keep_ids = [r[0] for r in sqlite3.connect(OUT / "quran-v1.sqlite").execute("SELECT ayah_id FROM ayah")]
    lo, hi = min(i for i in keep_ids if i > 7), max(keep_ids)
    copy(
        DIST / "tafsir-ibn-kathir-en.sqlite",
        OUT / "tafsir-ibn-kathir-en.sqlite",
        {
            "pack_meta": "1",
            "source": "1",
            "tafsir": f"end_ayah_id >= 1 AND start_ayah_id <= 7 OR (end_ayah_id >= {lo} AND start_ayah_id <= {hi})",
        },
    )
    make_hadith(DIST / "hadith-sunnah-v1.sqlite", OUT / "hadith-sunnah-v1.sqlite")
    for f in sorted(OUT.iterdir()):
        print(f"{f.name}: {f.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
