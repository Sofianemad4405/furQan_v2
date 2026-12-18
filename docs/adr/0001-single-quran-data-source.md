# ADR 0001: Single Canonical Quran Data Source

- Date: 2026-12-13
- Status: Accepted

## Context

Quran verse text was previously stored and read from five separate places:

1. `assets/quran/db/Quraan.db` (SQLite, 6,236 ayahs in Imlaei script with diacritics)
2. `lib/features/quran_renderer/data/quran_data/quran_text.dart` (2.2 MB hardcoded Dart list)
3. `lib/features/quran_renderer/data/quran_data/quran_text_normal.dart` (1.2 MB unused Dart list)
4. `lib/features/search/data/data_source/quran_mormalized.dart` (1.2 MB Dart list duplicating `quran_text_normal.dart`)
5. Hive box `surahs` caching surah metadata in `ReadingRepoImpl`

In addition, `NormalizedSearchDataSource` copied `Quraan.db` a second time to `quran_search.db` just to host a `search_history` table and ran N+1 queries per search result.

## Decision

- `assets/quran/db/Quraan.db` accessed via `QuranDbDataSource` is the single canonical source of Quran verse text.
- `QuranDbDataSource.init()` loads all 6,236 ayahs once at startup, caches them in memory, and populates the synchronous `QuranDataService.getVerse()` lookup cache.
- `NormalizedSearchDataSource` builds its normalized in-memory search index from `QuranDbDataSource.getAllAyahs()` and stores search history in a small dedicated `search_history.db`.
- `assets/quran/mushaf_layout.json` and per-page QCF fonts remain the layout and glyph source for the Mushaf page renderer.
- `assets/quran/db/qpc-hafs-tajweed.db` remains only for word-level Tajweed color markup.
- All three hardcoded Dart Quran text files, unused `LocalSearchDataSource` / `MushafLayoutDataSource`, and the Hive `surahs` box (`hive`, `hive_flutter`, `hive_generator`) are removed.

## Consequences

- Removed ~99,000 lines (~4.6 MB) of hardcoded Dart Quran text from the compiled binary.
- Eliminated the duplicate 1.5 MB `quran_search.db` copy on user devices and N+1 search queries.
- Standard Arabic search queries (such as `الرحمن الرحيم` and `ذلك الكتاب`) now match directly against normalized Imlaei text from `Quraan.db`.
- Repaired the previously empty An-Naml 27:30 row in `Quraan.db` (schema `user_version = 2`), with automatic re-copy for existing installs and an integrity test covering all 6,236 ayahs.
- New features must read Quran text through `QuranDbDataSource` or `QuranDataService.getVerse()` and never add another Quran text copy.
