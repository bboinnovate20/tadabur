"""Writes assets/fixtures/onboarding_quran.json: the Quran text shown in onboarding.

    python3 -I tool/gen_onboarding_quran.py      (run from app/)

Everything comes from the catalog pack (catalog/dist/quran-v1.sqlite); nothing is
typed by hand. Two pieces:

- welcome: the opening of An-Nisa 4:82 up to its first pause mark (U+06DA),
  and the first sentence of its Saheeh International translation.
- first_task: Ash-Sharh 94:5-6 with Saheeh International.

The full catalog reader replaces this fixture with the Quran feature.
"""
import hashlib
import json
import sqlite3
from pathlib import Path

PACK = Path(__file__).resolve().parents[2] / "catalog" / "dist" / "quran-v1.sqlite"
OUT = Path(__file__).resolve().parents[1] / "assets" / "fixtures" / "onboarding_quran.json"
PAUSE = "ۚ"  # ARABIC SMALL HIGH JEEM, a pause mark in the Uthmani text


def ayah(c: sqlite3.Connection, surah: int, n: int) -> dict:
    ayah_id, text = c.execute(
        "select ayah_id, text_uthmani from ayah where surah = ? and ayah = ?", (surah, n)
    ).fetchone()
    (translation,) = c.execute(
        "select text_plain from translation where translation_id = 'saheeh' and ayah_id = ?", (ayah_id,)
    ).fetchone()
    return {"surah": surah, "ayah": n, "text": text, "translation": translation}


def surah_name(c: sqlite3.Connection, surah: int) -> str:
    return c.execute("select name_translit from surah where surah = ?", (surah,)).fetchone()[0]


def main() -> None:
    c = sqlite3.connect(f"file:{PACK}?mode=ro", uri=True)
    welcome = ayah(c, 4, 82)
    head = welcome["text"].split(PAUSE)[0].strip()
    sentence = welcome["translation"].split("?")[0] + "?"
    assert head and welcome["text"].startswith(head) and welcome["translation"].startswith(sentence)
    out = {
        "source": f"catalog/dist/quran-v1.sqlite (sha256 {hashlib.sha256(PACK.read_bytes()).hexdigest()[:12]}); "
        "text_uthmani + Saheeh International (Quran Foundation)",
        "welcome": {
            "surah": 4,
            "ayah": 82,
            "surahName": surah_name(c, 4),
            "excerpt": head,
            "translationExcerpt": sentence,
        },
        "firstTask": {
            "surah": 94,
            "surahName": surah_name(c, 94),
            "translationName": "Saheeh International",
            "ayat": [ayah(c, 94, 5), ayah(c, 94, 6)],
        },
    }
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
