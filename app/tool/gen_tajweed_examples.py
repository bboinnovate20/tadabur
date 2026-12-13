"""Cuts the colour key's example clips from Husary's recitation (nothing typed by hand).

    python3 -I tool/gen_tajweed_examples.py      (run from app/, after `catalog.build`)

For each key entry: the example word(s), their Uthmani text and tajweed spans from the
catalog pack, and a clip cut from the ayah's Husary audio at the pack's word timings.
Writes assets/audio/tajweed/<rule>.mp3 and assets/audio/tajweed/examples.json.
The examples were proposed on 25 Nov 2026 and need review by a teacher before release.
"""

import json
import sqlite3
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PACK = ROOT / "catalog" / "dist" / "quran-v1.sqlite"
OUT = ROOT / "app" / "assets" / "audio" / "tajweed"

# rule -> (surah, ayah, first word, last word); word positions as in the pack's timings.
EXAMPLES = {
    "ghunnah": (114, 6, 2, 2),  # ٱلْجِنَّةِ
    "tafkhim": (1, 6, 2, 2),  # ٱلصِّرَٰطَ
    "qalqalah": (112, 1, 4, 4),  # أَحَدٌ, stopping
    "silent": (91, 1, 1, 1),  # وَٱلشَّمْسِ
    "madd2": (1, 4, 1, 1),  # مَـٰلِكِ
    "madd246": (1, 2, 4, 4),  # ٱلْعَـٰلَمِينَ, stopping
    "madd45": (110, 1, 2, 2),  # جَآءَ
    "madd6": (1, 7, 9, 9),  # ٱلضَّآلِّينَ
}
LEAD_MS, TAIL_MS = 60, 180


def word_bounds(text: str) -> list[tuple[int, int]]:
    """[start, end) of each word; a standalone pause mark belongs to the word before."""
    out, i = [], 0
    for tok in text.split(" "):
        if tok and not all("ۖ" <= c <= "ۜ" for c in tok):
            out.append((i, i + len(tok)))
        elif tok and out:
            out[-1] = (out[-1][0], i + len(tok))
        i += len(tok) + 1
    return out


def main() -> None:
    db = sqlite3.connect(f"file:{PACK}?mode=ro", uri=True)
    names = dict(db.execute("SELECT rule_id, name FROM tajweed_rule"))
    OUT.mkdir(parents=True, exist_ok=True)
    examples = {}
    with tempfile.TemporaryDirectory() as tmp:
        for rule, (surah, ayah, first, last) in EXAMPLES.items():
            ayah_id, text, url = db.execute(
                "SELECT a.ayah_id, a.text_uthmani, r.url FROM ayah a JOIN recitation r "
                "USING (ayah_id) WHERE r.reciter_id = 'husary' AND a.surah = ? AND a.ayah = ?",
                (surah, ayah),
            ).fetchone()
            (start_ms,) = db.execute(
                "SELECT start_ms FROM recitation_segment WHERE reciter_id = 'husary' "
                "AND ayah_id = ? AND word_position = ?",
                (ayah_id, first),
            ).fetchone()
            (end_ms,) = db.execute(
                "SELECT end_ms FROM recitation_segment WHERE reciter_id = 'husary' "
                "AND ayah_id = ? AND word_position = ?",
                (ayah_id, last),
            ).fetchone()
            bounds = word_bounds(text)
            s, e = bounds[first - 1][0], bounds[last - 1][1]
            row = db.execute(
                "SELECT spans FROM tajweed WHERE script_id = 'uthmani' AND ayah_id = ?",
                (ayah_id,),
            ).fetchone()
            spans = []
            for item in (row[0].split(" ") if row else []):
                a, b, r = map(int, item.split(":"))
                if a >= s and b <= e:
                    spans.append([a - s, b - s, names[r]])
            mp3 = Path(tmp) / f"{surah:03}{ayah:03}.mp3"
            if not mp3.exists():
                with urllib.request.urlopen(url, timeout=60) as resp:  # noqa: S310
                    mp3.write_bytes(resp.read())
            clip = OUT / f"{rule}.mp3"
            subprocess.run(  # noqa: S603
                [
                    "ffmpeg", "-loglevel", "error", "-y", "-i", str(mp3),
                    "-ss", f"{max(0, start_ms - LEAD_MS) / 1000:.3f}",
                    "-to", f"{(end_ms + TAIL_MS) / 1000:.3f}",
                    "-ac", "1", "-b:a", "48k", "-map_metadata", "-1", str(clip),
                ],
                check=True,
            )  # fmt: skip
            examples[rule] = {
                "surah": surah,
                "ayah": ayah,
                "text": text[s:e],
                "spans": spans,
                "clip": f"assets/audio/tajweed/{rule}.mp3",
            }
            print(f"{rule:16} {surah}:{ayah} {text[s:e]}  {clip.stat().st_size // 1024} KB")
    (OUT / "examples.json").write_text(
        json.dumps(examples, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )
    (OUT / "CREDITS.txt").write_text(
        "Recitation: Mahmoud Khalil Al-Husary (everyayah.com, via Quran Foundation's\n"
        "recitation 6), cut at Quran Foundation's word timings. Quran text and tajweed\n"
        "rules: Quran Foundation (quran.com).\n"
    )


if __name__ == "__main__":
    sys.exit(main())
