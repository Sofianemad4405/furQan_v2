#!/usr/bin/env python3
"""
Adds / refreshes localised English fields to every entry in
assets/data/ramadan_admonitions.json:

  - verse_source_en
  - hadith_source_en
  - dua_source_en
  - references_en

Safe to re-run multiple times (idempotent).
"""

import json, re, os

# ── Arabic → English lookup table ────────────────────────────────────────────
SOURCE_MAP = {
    "صحيح البخاري":  "Sahih al-Bukhari",
    "صحيح مسلم":     "Sahih Muslim",
    "سنن أبي داود":  "Sunan Abu Dawud",
    "سنن الترمذي":   "Jami' al-Tirmidhi",
    "سنن ابن ماجه":  "Sunan Ibn Majah",
    "سنن النسائي":   "Sunan al-Nasa'i",
    "مسند أحمد":     "Musnad Ahmad",
    # Quran surahs
    "سورة البقرة":    "Surah Al-Baqarah",
    "سورة آل عمران":  "Surah Al 'Imran",
    "سورة النساء":    "Surah An-Nisa",
    "سورة المائدة":   "Surah Al-Ma'idah",
    "سورة التوبة":    "Surah At-Tawbah",
    "سورة إبراهيم":   "Surah Ibrahim",
    "سورة الإسراء":   "Surah Al-Isra",
    "سورة الكهف":    "Surah Al-Kahf",
    "سورة مريم":     "Surah Maryam",
    "سورة طه":       "Surah Ta-Ha",
    "سورة الحج":     "Surah Al-Hajj",
    "سورة المؤمنون":  "Surah Al-Mu'minun",
    "سورة النور":     "Surah An-Nur",
    "سورة الفرقان":   "Surah Al-Furqan",
    "سورة الزمر":     "Surah Az-Zumar",
    "سورة غافر":      "Surah Ghafir",
    "سورة ق":        "Surah Qaf",
    "سورة الرعد":     "Surah Ar-Ra'd",
    "سورة نوح":       "Surah Nuh",
    "سورة المزمل":    "Surah Al-Muzzammil",
    "سورة الحديد":    "Surah Al-Hadid",
    "سورة الحشر":     "Surah Al-Hashr",
    "سورة الحجرات":   "Surah Al-Hujurat",
    "سورة الإنسان":   "Surah Al-Insan",
    "سورة النحل":     "Surah An-Nahl",
    "سورة الأنبياء":  "Surah Al-Anbiya",
    "سورة القلم":     "Surah Al-Qalam",
    "سورة القدر":     "Surah Al-Qadr",
    "سورة الأعلى":    "Surah Al-A'la",
    "سورة الحجر":     "Surah Al-Hijr",
}

def translate_ref(ref: str) -> str:
    """Translate a single reference token (used for each element of `references`)."""
    ref = ref.strip()
    if ref in SOURCE_MAP:
        return SOURCE_MAP[ref]
    # "سورة X - آية N"
    m = re.match(r'^(سورة\s+\S+)\s*[-–]\s*آية\s+(\S+)$', ref)
    if m:
        return f"{SOURCE_MAP.get(m.group(1).strip(), m.group(1).strip())} – Verse {m.group(2)}"
    for ar, en in SOURCE_MAP.items():
        if ref.startswith(ar):
            return f"{en} {ref[len(ar):].strip()}"
    return ref


def translate_source(src: str) -> str:
    """
    Generic source translator used for verse_source, hadith_source and dua_source.
    Handles patterns such as:
      - "سورة البقرة - آية 183"
      - "صحيح البخاري (38) وصحيح مسلم (760)"
      - "سنن الترمذي (1987) - حسن صحيح"
      - "من جوامع الدعاء المأثور"
      - "من الأدعية المأثورة - انظر سنن أبي داود"
    """
    src = src.strip()
    if not src:
        return src

    # ── Fixed phrases ─────────────────────────────────────────────────────────
    if src in ("من جوامع الدعاء المأثور", "من الأدعية الجامعة"):
        return "Authentic collected supplications (Ma'thur)"

    if src.startswith("من الأدعية المأثورة"):
        rest = src[len("من الأدعية المأثورة"):].strip(" -—–")
        if rest:
            rest = rest.replace("انظر", "").strip()
            rest = translate_ref(rest)
            return f"Authentic supplications – see {rest}"
        return "Authentic supplications (Ma'thur)"

    # ── Surah + Ayah ─────────────────────────────────────────────────────────
    # e.g. "سورة البقرة - آية 183"  or  "سورة المزمل - آية 1-2"
    m = re.match(r'^(سورة\s+\S+)\s*[-–]\s*آية\s+(.+)$', src)
    if m:
        surah_ar = m.group(1).strip()
        ayah = m.group(2).strip()
        surah_en = SOURCE_MAP.get(surah_ar, surah_ar)
        return f"{surah_en} – Verse {ayah}"

    # ── General: replace all known Arabic names, then handle grade keywords ──
    result = src

    # Replace source names (longest first to avoid partial matches)
    for ar in sorted(SOURCE_MAP, key=len, reverse=True):
        result = result.replace(ar, SOURCE_MAP[ar])

    # Grade descriptors — compound phrases before single words
    result = result.replace("إسناده صحيح",    "chain is Sahih")
    result = result.replace("صحّحه الألباني",  "graded Sahih by Al-Albani")
    result = result.replace("صححه الألباني",   "graded Sahih by Al-Albani")
    result = result.replace("حسّنه الألباني",  "graded Hasan by Al-Albani")
    result = result.replace("حسنه الألباني",   "graded Hasan by Al-Albani")
    result = result.replace("رواه البيهقي وحسّنه الألباني", "narrated by Al-Bayhaqi, graded Hasan by Al-Albani")
    result = result.replace("رواه البيهقي وحسنه الألباني",  "narrated by Al-Bayhaqi, graded Hasan by Al-Albani")

    result = result.replace("رواه البيهقي وحسّنه الألباني",
                            "narrated by Al-Bayhaqi, graded Hasan by Al-Albani")
    result = result.replace("رواه البيهقي وحسنه الألباني",
                            "narrated by Al-Bayhaqi, graded Hasan by Al-Albani")
    result = result.replace("رواه البيهقي", "narrated by Al-Bayhaqi")

    # Arabic connector "و" between refs after source-name substitution
    result = re.sub(r'\s*و\s*', ' and ', result)

    # Remaining Arabic grade words
    result = result.replace("حسن صحيح", "Hasan Sahih")
    result = result.replace("صحيح", "Sahih")
    result = result.replace("حسن",  "Hasan")
    result = result.replace("آية", "Verse")
    result = result.replace("انظر", "see")

    # Dash connectors: only replace " - " (space-hyphen-space) as separator,
    # NOT hyphens inside already-English names like "al-Bukhari".
    result = re.sub(r'(?<=\S) - (?=\S)', ' \u2013 ', result)

    result = re.sub(r'\s{2,}', ' ', result).strip()
    return result


def translate_refs_list(refs: list) -> list:
    return [translate_ref(r) for r in refs]


# ── Main ──────────────────────────────────────────────────────────────────────
path = os.path.abspath(
    os.path.join(os.path.dirname(__file__), '../assets/data/ramadan_admonitions.json')
)

with open(path, encoding='utf-8') as f:
    data = json.load(f)

for entry in data:
    entry['verse_source_en']  = translate_source(entry.get('verse_source', ''))
    entry['hadith_source_en'] = translate_source(entry.get('hadith_source', ''))
    entry['dua_source_en']    = translate_source(entry.get('dua_source', ''))
    entry['references_en']    = translate_refs_list(entry.get('references', []))

with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print(f"Updated {len(data)} entries.\n")
for e in data:
    print(f"Day {e['day']:2d}")
    print(f"  verse_source_en : {e['verse_source_en']}")
    print(f"  hadith_source_en: {e['hadith_source_en']}")
    print(f"  dua_source_en   : {e['dua_source_en']}")
    print(f"  references_en   : {e['references_en']}")
