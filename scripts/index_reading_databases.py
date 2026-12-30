"""Build the lookup indexes on the four read-only SQLite assets."""

import sqlite3
from pathlib import Path

# Keep these versions in sync with the BundledDatabase declarations in Dart.
DATABASES = [
    ("quran/db/Quraan.db", 3, '"ALL"', "SURA_num, AYA_num"),
    ("quran/db/qpc-hafs-tajweed.db", 1, "words", "surah, ayah, word"),
    ("syllables/syllables-transliteration.db", 1, "transliterations", "sura, ayah"),
    ("matching_sqlites/matching-ayah.db", 1, "similar_ayahs", "verse_key"),
]


def build_index(path, version, table, columns):
    asset = Path("assets", path)
    if not asset.is_file():
        raise FileNotFoundError(asset)
    with sqlite3.connect(asset) as db:
        current = db.execute("PRAGMA user_version").fetchone()[0]
        if current > version:
            raise ValueError(f"Refusing to downgrade {asset}")
        db.execute("BEGIN")
        db.execute(f"CREATE INDEX IF NOT EXISTS idx_lookup ON {table} ({columns})")
        db.execute("ANALYZE")
        db.execute(f"PRAGMA user_version = {version}")
        if db.execute("PRAGMA integrity_check").fetchall() != [("ok",)]:
            raise ValueError(f"Failed integrity check for {asset}")


if __name__ == "__main__":
    for spec in DATABASES:
        build_index(*spec)
