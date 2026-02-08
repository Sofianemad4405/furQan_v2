# Search Architecture & SQLite Implementation

## Overview

The search functionality in FurQan v2 is built on a high-performance, local **SQLite** database. It achieves quasi-logarithmic $O(\log n)$ lookup performance for exact and prefix matches through efficient indexing and data normalization.

## Core Components

### 1. Database Schema (`quran_ayah_table`)

The Quran is stored in a structured table optimized for search:

- **`surah_number` & `number_in_surah`**: Composite Primary Key.
- **`text`**: The original Uthmani text for display.
- **`text_normalized`**: A pre-processed version of the text (Tashkeel removed, unification of Alifs/Yaas) specifically for searching.

### 2. The $O(\log n)$ Advantage: Indexing

The performance secret lies in the **B-Tree Index** created on the normalized column:

```sql
CREATE INDEX IF NOT EXISTS idx_ayah_text_normalized
ON quran_ayah_table (text_normalized)
```

- **B-Tree Structure**: SQLite stores the normalized text in a sorted tree structure.
- **Logarithmic Lookup**: Finding a row by its normalized text takes steps proportional to the logarithm of the total rows ($\log_2 6236 \approx 13$ steps), rather than scanning every row (6236 steps).
- **Prefix Optimization**: Queries like `text LIKE 'word%'` also utilize this index efficiently.

## Search Workflow

### Step 1: Normalization & Stemming

When a user searches for "المؤمنون" (The Believers):

1. **Normalization**: The query is stripped of diacritics (`ArabicNormalizer`).
2. **Variant Generation**: The system generates "root-like" variants by stripping common prefixes (e.g., `ال`, `و`) and suffixes (e.g., `ون`, `ين`).
   - _Input_: "المؤمنون"
   - _Variants_: ["المؤمنون", "مؤمن", ...]

### Step 2: Query Execution

The data source constructs an optimized SQL query utilizing the generated variants:

```sql
SELECT * FROM quran_ayah_table
WHERE text_normalized LIKE '%variant1%'
   OR text_normalized LIKE '%variant2%'
```

### Step 3: Performance Characteristics

- **Exact Matches (`=`):** Uses the Index -> **$O(\log n)$** (Instant).
- **Prefix Matches (`term%`):** Uses the Index -> **$O(\log n)$** (Instant).
- **Substring Matches (`%term%`):** Requires a Table Scan -> **$O(n)$**.
  - _Note_: Even with $O(n)$, scanning 6236 lightweight text rows takes only milliseconds on modern devices, effectively feeling instantaneous.

## Data Lifecycle

1. **Initialization**: On first launch, `quran.json` is parsed.
2. **Bulk Insertion**: Data is inserted using a transaction for speed.
3. **Re-indexing**: If the normalization algorithm version (`_normalizerVersion`) changes, the database automatically detects this and rebuilds the index to ensure search consistency.

## Code Reference

The core logic resides in `lib/features/search/data/data_source/local_search_data_source.dart`.

- `_createTables()`: Sets up schema and indices.
- `search()`: Orchestrates normalization, query building, and execution.
