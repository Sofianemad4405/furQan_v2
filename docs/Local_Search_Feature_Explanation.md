# Local Search Feature Documentation

This document explains the implementation of the `LocalSearchDataSource` class, which powers the offline Quran search functionality in the app.

## Overview

The `LocalSearchDataSource` class provides a robust, offline-capable search engine for the Quran. Instead of relying on an API, it uses a local SQLite database (via the Drift package) to store and query Quranic text. This ensures fast, privacy-focused searches without internet connectivity.

**Key Features:**

- **Offline Capability:** Fully functional without internet.
- **Normalized Search:** Handles Arabic variations (tashkeel, alef forms, etc.).
- **Smart Root Matching:** Intelligently strips common Arabic prefixes and suffixes to find relevant matches even if the form differs slightly.
- **Exact vs. Broad Search:** Supports searching for exact phrases or general occurrences.
- **Pagination:** Efficiently loads results in chunks.
- **Automatic Indexing:** Automatically initializes and updates its local database from a JSON source.

---

## Architecture & State

### Dependencies

- `AppDatabase`: The Drift database instance used for executing raw SQL queries (`customStatement`, `customSelect`).
- `AssetBundle`: Used to load the initial Quran data from `assets/quran/quran.json`.

### State Variables

- `_isInitialized`: A boolean flag to prevent redundant initialization calls locally.
- `_normalizerVersion`: A static integer tracking the version of the text normalization algorithm. If this version increases, the app knows it needs to rebuild the search index to apply the new normalization rules.

---

## Initialization Flow

The initialization logic ensures the database is ready for searching. It handles table creation, data loading, and upgrades.

### 1. `initialize()`

This is the entry point. It follows these steps:

1.  **Create Tables**: Calls `_createTables()` to ensure the schema exists.
2.  **Check Data**: Queries `quran_ayah_table` to see if data exists.
3.  **Version Check**: If data exists, it calls `_needsReindex()` to see if the stored data was created with an older normalizer version.
    - If outdated, it calls `_clearAndReload()` to rebuild the index.
    - If current, it marks initialization as complete.
4.  **Initial Load**: If no data exists, it calls `_loadQuranData()`.

### 2. `_createTables()`

Defines the SQLite schema manually using `customStatement`.

- **`quran_surah_table`**: Stores metadata for Surahs (Name, Number, Transliteration, Type).
- **`quran_ayah_table`**: Stores Ayah text.
  - `text`: The original Othmani text.
  - `text_normalized`: The text stripped of diacritics and normalized for searching.
  - `normalizer_version`: Tracks which version of the logic created this row.
- **Indices**: Creates an index on `text_normalized` to significantly speed up `LIKE` queries.

### 3. `_loadQuranData()`

Populates the database from the bundled JSON file.

1.  Loads `assets/quran/quran.json`.
2.  Iterates through Surahs and Verses.
3.  **Normalization**: Applies `ArabicNormalizer.normalize(text)` to every verse before insertion. This ensures the stored searchable text matches the format of user queries.
4.  Inserts data into both tables using a transaction for speed and atomicity.

---

## Search Logic

The core search functionality is implemented in the `search()` method.

### 1. Input Processing

- **Normalization**: The user's query is normalized using the same `ArabicNormalizer` used during indexing.
- **Root Extraction**: The method `_generateSearchVariants()` is called.

### 2. Smart Root Matching (`_generateSearchVariants`)

This is a critical algorithm for Arabic search. It takes the normalized user query and generates a list of "variants" by stripping common prefixes and suffixes.

- **Prefixes removed**: 'ال' (the), 'و' (and), 'ف' (so), etc.
- **Suffixes removed**: 'ون' (plural), 'هم' (them), 'ها' (her), etc.

_Example:_
If the user searches for "**والسماء**" (And the sky):

1.  Stripping "و" -> "السماء"
2.  Stripping "ال" -> "سماء"
3.  The search will look for "والسماء", "السماء", and "سماء", forcing matches even if the user typed a specific grammatical form.

### 3. Query Construction

The method builds a dynamic SQL query using `OR` conditions for all generated variants.

**Exact Search (`exactSearch: true`)**
Checks for the word boundaries:

- `% term %` (Word in the middle)
- `term %` (Word at start)
- `% term` (Word at end)
- `term` (Exact complete match)

**Broad Search (`exactSearch: false`)**

- `%term%` (Substring match anywhere)

### 4. Execution & Pagination

1.  **Count Query**: First, it runs a `COUNT(*)` query with the generated `WHERE` clause to get the total number of matches.
2.  **Data Query**: Then it runs the full `SELECT` query with `LIMIT` and `OFFSET` for pagination.
3.  **Joins**: It joins `quran_ayah_table` with `quran_surah_table` to return complete context (Surah name, etc.) with every result.

---

## Result Processing

The raw database rows are converted into rich `SearchAyah` objects.

### Metadata Calculation

Since the database might strictly store Surah/Ayah numbers, helper methods perform calculations on the fly:

- **`_calculateGlobalAyahNumber`**: Determines the absolute ayah ID (1-6236) by summing verse counts of preceding surahs.
- **`_calculateAyahMetadata`**: _Approximates_ the location of the Ayah in the physical Mushaf (Juz, Page, Manzil, etc.) using standard formulas.

### Response

Returns a `SearchResponse` object containing:

- The list of `SearchAyah` results.
- Total count (for UI pagination).
- Metadata about the search context (was it exact? was it Arabic?).

---

## Methods Summary

| Method                         | Purpose                                                        |
| :----------------------------- | :------------------------------------------------------------- |
| `initialize()`                 | Public API to ensure DB is ready. Handles version migrations.  |
| `search(...)`                  | Main public API. Performs the text search and returns results. |
| `_createTables()`              | Executes SQL DDL to create tables and indices.                 |
| `_loadQuranData()`             | Parses JSON asset and batches inserts into SQLite.             |
| `_needsReindex()`              | Checks if the existing data is stale (old normalizer version). |
| `_generateSearchVariants()`    | Intelligence layer. Generates root words from user input.      |
| `_calculateGlobalAyahNumber()` | Helper to convert (Surah, Ayah) -> Global ID.                  |
| `_calculateAyahMetadata()`     | Helper to estimate Juz/Page based on Global ID.                |
