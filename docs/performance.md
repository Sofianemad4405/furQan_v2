# Performance verification for issue #25

The comparison uses Flutter 3.38.10 on Linux and a checkout of `9668cdd`. Run
`flutter test --no-pub scripts/performance_test.dart -r expanded` after
`flutter pub get` and Git LFS checkout. For the baseline, copy the same test
script into the old checkout. Each time is the median of five runs in one
process. Cold means a new data source, with host file caches and the Dart VM
still warm. These timings measure headless workloads. They cannot establish
device frame rate, battery life, or time to first paint.

| Workload | Baseline | Updated |
| --- | ---: | ---: |
| Quran cache warmup on an open DB | 52.4 ms | 56.6 ms |
| All 114 Mushaf surahs with English translations after warmup | 246.0 ms | 31.8 ms |
| Ten Arabic Azkar categories, cold | 66.2 ms | 17.5 ms |
| Same ten categories, warm | 64.9 ms | 0.7 ms |
| Search initialization including history | 70.6 ms | 29.7 ms |
| Ten ranked Arabic searches | 179.7 ms | 70.1 ms |
| 60 dark background frames with animations and decorations on | 175.3 ms | 58.5 ms |
| 60 light background frames with animations and decorations on | 139.3 ms | 47.5 ms |
| Pages still mounted after 30 visits in the basic PageView | 30 | 1 |

The background test holds the same blur overlay constant for both runs.
Animations and decorations default to off. The reader that enables implicit
scrolling also keeps adjacent pages. A separate widget test checks that the
mounted count stays at three or fewer. The engine can still retain loaded fonts.

## Decisions

- SQLite used full scans for all four lookup tables. The tests check indexed
  query plans, replacement of older copies, and reuse of current copies.
  All 99,692 source rows across the four assets matched before and after.
  To rebuild the indexes after replacing the databases, run
  `python3 scripts/index_reading_databases.py`. Increase the affected version
  in the script and its Dart data source together when the content changes.
- Grouping existing ayahs during warmup adds a small cost within the observed
  variance. It eliminates the next 114 database calls. Warmup itself showed
  no clear speedup. Independent plugin setup overlaps the initial read while
  the synchronous verse cache and notification listeners remain startup prerequisites.
- Search history opens without reading Quran text. A worker isolate normalizes
  verses on demand. Escaped literal patterns preserve substring matching,
  including short queries and the phrase, all-terms and any-term ranking.
  Normalized output matched for all 6,236 verses and result order matched for
  16 queries in both search modes. No device-specific FTS5 extension is required.
- The four indexes add 1,372,160 raw bytes. Narrowing the asset manifest saves
  56,510 bytes. The 605 offline fonts stay bundled so every page works on a
  fresh install without a download. The unbundled artwork and Indonesian
  translations do not affect install size.
- Reading time still samples visibility every ten seconds. Six samples share
  one write, with partial batches flushed on pause, exit or disabling reading
  mode. Abrupt termination without a lifecycle callback can lose the pending
  part of a minute. Check cold launch, notification taps, prayer rollover and
  sustained scrolling on physical hardware before claiming device gains.
