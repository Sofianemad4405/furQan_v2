"""Build assets/quran/mushaf_layout.json: the exact 15-line layout of the Madani Mushaf.

The QCF v2 page fonts (assets/uthmani_fonts/QCF2xxx.woff) draw each word as one or more
glyphs whose widths are designed for a fixed line of the printed page. Rendering them
well needs the real line breaks, which the app did not have. This script takes the
line numbers from the quran.com API and writes them as a compact JSON asset.

Usage, from the repository root:

    python3 scripts/build_mushaf_layout.py fetch CACHE_DIR    # 604 API calls, once
    python3 scripts/build_mushaf_layout.py build CACHE_DIR    # writes the asset

Output: {"pages": [page, ...604]}, each page a list of lines from the top:
    ["h", surah]                 surah header
    ["b"]                        basmala
    [[surah, ayah, "g g g"], ...] text line: one segment per ayah, words separated by
                                 spaces, each word is its QCF glyph string
Pages 1 and 2 hold only their used lines; they are set as a centred block.

The build checks that every glyph exists in its page font (needs fontTools) and that the
glyphs per ayah equal the qcfData in quran_text.dart.
"""

import json
import re
import sys
import time
import urllib.request
from pathlib import Path

API = (
    "https://api.quran.com/api/v4/verses/by_page/{page}"
    "?words=true&word_fields=code_v2,line_number,page_number&fields=verse_key&per_page=50"
)
PAGES = range(1, 605)
NO_BASMALA = {1, 9}  # Al-Fatiha's basmala is its first ayah; At-Tawbah has none.


def fetch(cache: Path) -> None:
    cache.mkdir(parents=True, exist_ok=True)
    for page in PAGES:
        target = cache / f"p{page}.json"
        if target.exists() and target.stat().st_size:
            continue
        with urllib.request.urlopen(API.format(page=page), timeout=30) as response:
            data = json.load(response)
        if data["pagination"]["next_page"]:
            sys.exit(f"page {page}: more than 50 verses, raise per_page")
        target.write_text(json.dumps(data, ensure_ascii=False))
        time.sleep(0.05)


def build(cache: Path) -> None:
    # Words keyed by the page and line they are printed on (a word's own page_number,
    # not the page the API filed its verse under).
    lines: dict[tuple[int, int], list[list]] = {}
    verse_glyphs: dict[tuple[int, int], str] = {}
    for page in PAGES:
        for verse in json.loads((cache / f"p{page}.json").read_text())["verses"]:
            surah, ayah = map(int, verse["verse_key"].split(":"))
            if (surah, ayah) in verse_glyphs:
                continue
            verse_glyphs[(surah, ayah)] = "".join(w["code_v2"].replace(" ", "") for w in verse["words"])
            for word in verse["words"]:
                segments = lines.setdefault((word["page_number"], word["line_number"]), [])
                glyphs = word["code_v2"].replace(" ", "")
                if segments and segments[-1][:2] == [surah, ayah]:
                    segments[-1][2] += " " + glyphs
                else:
                    segments.append([surah, ayah, glyphs])

    # Lines without words are surah headers and basmalas. Walk every slot of the
    # Mushaf in order and give the empty slots just before a surah's first ayah to its
    # basmala and header. A header can sit on line 15 with its basmala on the next page.
    slots = [(page, line) for page in PAGES for line in range(1, 16)]
    filled: dict[tuple[int, int], list] = {slot: lines[slot] for slot in slots if slot in lines}
    for index, slot in enumerate(slots):
        segments = lines.get(slot)
        if not segments or segments[0][1] != 1:
            continue
        if index > 0 and lines.get(slots[index - 1], [[0, 0]])[-1][0] == segments[0][0]:
            continue  # this surah already started on the previous line
        surah = segments[0][0]
        wanted = [["h", surah]] + ([] if surah in NO_BASMALA else [["b"]])
        back = index - 1
        for item in reversed(wanted):
            if back < 0 or slots[back] in filled:
                sys.exit(f"no free line for {item} of surah {surah} before {slot}")
            filled[slots[back]] = item
            back -= 1

    pages = []
    for page in PAGES:
        page_lines = [filled[(page, line)] for line in range(1, 16) if (page, line) in filled]
        if page > 2 and len(page_lines) != 15:
            sys.exit(f"page {page} has {len(page_lines)} lines")
        pages.append(page_lines)

    check(pages, verse_glyphs)
    out = Path("assets/quran/mushaf_layout.json")
    out.write_text(json.dumps({"pages": pages}, ensure_ascii=False, separators=(",", ":")))
    print(f"wrote {out} ({out.stat().st_size // 1024} KB)")


def check(pages: list, verse_glyphs: dict) -> None:
    source = Path("lib/features/quran_renderer/data/quran_data/quran_text.dart").read_text()
    qcf = {
        (int(s), int(a)): q.replace(" ", "")
        for s, a, q in re.findall(r'"surah_number": (\d+),\s*"verse_number": (\d+),\s*"qcfData": "([^"]*)"', source)
    }
    wrong = [key for key, glyphs in verse_glyphs.items() if qcf.get(key) != glyphs]
    if wrong or len(verse_glyphs) != 6236:
        sys.exit(f"glyphs differ from quran_text.dart for {len(wrong)} ayahs, e.g. {wrong[:5]}")

    try:
        from fontTools.ttLib import TTFont
    except ImportError:
        print("fontTools not installed: skipped the font coverage check")
        return
    missing = {}
    for number, page in enumerate(pages, start=1):
        cmap = TTFont(f"assets/uthmani_fonts/QCF2{number:03d}.woff").getBestCmap()
        used = {ord(c) for line in page if isinstance(line[0], list) for seg in line for c in seg[2] if c != " "}
        if used - set(cmap):
            missing[number] = sorted(hex(c) for c in used - set(cmap))
    if missing:
        sys.exit(f"page fonts miss glyphs: {missing}")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in {"fetch", "build"}:
        sys.exit(__doc__)
    {"fetch": fetch, "build": build}[sys.argv[1]](Path(sys.argv[2]))
