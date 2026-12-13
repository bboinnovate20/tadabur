"""Writes assets/fixtures/script_samples.json: sample Quran text for the on-demand script fonts.

    python3 -I tool/gen_script_samples.py      (run from app/)

All text comes from Quran Foundation Content Sync snapshots in catalog/sources/raw;
nothing is typed by hand. Al-Fatihah only: this is a design-system demo, the
real data arrives with the catalog pack.
"""
import hashlib
import json
from pathlib import Path

RAW = Path(__file__).resolve().parents[2] / "catalog" / "sources" / "raw"
OUT = Path(__file__).resolve().parents[1] / "assets" / "fixtures" / "script_samples.json"


def main() -> None:
    core_path = RAW / "qf" / "quran_core-1.json"
    v4_path = RAW / "qf-extra" / "mushafs-19.json"
    core = json.loads(core_path.read_text())["records"]
    words = [r for r in core if r["record_type"] == "word" and r["chapter_id"] == 1]
    words.sort(key=lambda r: (int(r["verse_key"].split(":")[1]), r["position"]))
    indopak: dict[str, list[str]] = {}
    for w in words:
        indopak.setdefault(w["verse_key"], []).append(w["text_indopak_nastaleeq"])

    v4 = json.loads(v4_path.read_text())["records"]
    page1 = [r for r in v4 if r["record_type"] == "mushaf_word" and r["page_number"] == 1]
    page1.sort(key=lambda r: (r["line_number"], r["position_in_line"]))
    lines: dict[int, list[str]] = {}
    for w in page1:
        lines.setdefault(w["line_number"], []).append(w["text"])

    def sha(p: Path) -> str:
        return hashlib.sha256(p.read_bytes()).hexdigest()

    out = {
        "source": {
            "indopak": f"QF quran_core:1 text_indopak_nastaleeq (sha256 {sha(core_path)[:12]})",
            "v4": f"QF mushafs:19 QCF V4 Tajweed layout (sha256 {sha(v4_path)[:12]})",
        },
        "indopak": [{"key": k, "text": " ".join(v)} for k, v in indopak.items()],
        "v4": {"page": 1, "lines": [{"line": n, "text": " ".join(t)} for n, t in sorted(lines.items())]},
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(f"wrote {OUT} ({len(out['indopak'])} IndoPak ayat, {len(out['v4']['lines'])} V4 lines)")


if __name__ == "__main__":
    main()
