# ADR 0002: One Stack per Concern

- Date: 2026-12-13
- Status: Accepted

## Context

The codebase previously mixed multiple overlapping libraries for the same concern:

- State and navigation: `flutter_bloc` (Cubit), `get` (GetX), and direct `provider` imports.
- Storage: `drift`, `sqflite`, `hive`, and `shared_preferences`.
- HTTP: `dio` (plus `retrofit` generated clients on top of Dio) and `package:http`.

## Decision

Standardize on one stack per concern:

1. **State and navigation**: `flutter_bloc` (Cubit) + standard Flutter `MaterialApp` with `appNavigatorKey`. `get` (GetX) and direct `provider` dependencies are removed.
2. **HTTP**: `dio` (with `retrofit` typed clients backed by Dio). Direct `package:http` usage and dependency are removed; file downloads stream to temporary files via `Dio.download()`.
3. **Storage** (clear single role per layer):
   - `drift` for structured user data (`AppDatabase`: progress, challenges, achievements, liked ayahs).
   - `sqflite` for read-only bundled/downloaded SQLite content databases (`Quraan.db`, Tajweed, Hadith, Topics, Recitation, Tafsir, and `search_history.db`).
   - `shared_preferences` for lightweight key-value preferences (`Prefs`).
   - `hive`, `hive_flutter`, and `hive_generator` are removed.

## Consequences

- Fewer competing patterns and smaller dependency surface (`get`, `provider`, `http`, `hive`, `hive_flutter`, `hive_generator` removed from direct dependencies).
- Navigation, dialogs, and locale switching go through standard Flutter `Navigator` and `BlocBuilder<LocaleCubit, Locale>` without GetX global state.
- Large database downloads (Tafsir, Recitation) stream to disk via `Dio.download()` with atomic `.tmp` rename instead of buffering full databases in memory.
