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

## Battery and memory follow-up

The next pass used `3a3a03f` as its starting point. The main risk was in
listening sessions. The screen requested a fresh progress cubit every second.
Each cubit subscribed to a database stream. The global audio player was already
recording the same time. The screen also left four listeners on the shared
player after closing.

| Scenario | Before | After |
| --- | ---: | ---: |
| Extra progress cubit requests in one simulated minute of playback | 60 | 0 |
| Player streams with a screen listener left after closing | 4 | 0 |
| Reading time saves per full minute in verse mode | 60 | 1 |
| Page fonts requested on opening page 300 in the reader | 9 | 3 |
| Page fonts requested on opening page 300 in Khatmah | 17 | 3 |

The listening test uses a fake player and counts requests to the progress
factory. It checks that the correct resume position survives. Playback credit
now comes only from the global player while it is playing and ready. The screen
still checkpoints position during playback. Prior listening totals are unchanged.

The visible timer tests simulate route changes, disabled tabs and lifecycle
transitions. The clock flushes completed samples on interruptions. Both readers
already use a PageView that builds the adjacent pages, so those pages
remain ready without a second preloading window. The three font files
around page 300 total 267,448 bytes. The former nine total 828,860 bytes, and
the former seventeen total 1,646,336 bytes. The effect on the native heap requires
separate measurement. A long reading session can still accumulate registered fonts.

### Phone verification before rollout

Compare the same release configuration on the same phone with fixed brightness,
network and audio volume. Use at least three runs per scenario after the first
database installation. Record Android process PSS, CPU time, wake locks and
battery discharge in each run. Separate a static page from continuous paging
to distinguish display power from rendering work.

1. Leave Home open, then background the app for 30 minutes without playback.
   Check for countdown work and unexpected wake locks.
2. Read for 30 minutes. Turn 100 pages and jump between distant surahs.
   Check memory after returning to Home. Verify that pages remain readable
   offline and foreground reading time matches the session.
3. Play downloaded audio for 30 minutes with the screen off. Reopen and close
   the player repeatedly. Verify that listening time is credited once, that
   position resumes correctly and that memory does not keep growing.
4. Cross a prayer boundary with the app closed. Verify the notification and
   widget independently before changing background scheduling.

### Emulator observations

The Android 35 x86_64 emulator ran an isolated release-mode build with a
temporary package suffix and debug signing. The existing installation and its
widget stayed intact. The test package was removed after the run.

- The APK occupied 99.2 MiB. Offline page and ornament fonts accounted for
  51.1 MiB in the archive. An ARM phone download or installed footprint can differ.
- In three consecutive samples per screen, the median process PSS was 133.0 MiB
  on Home and 155.4 MiB immediately after opening An-Nisa page 77. A later set
  on the same page settled at 153.3 MiB. The earlier build measured 130.2 and
  157.5 MiB on those screens. Variation is too large to claim a general RAM win.
- With notifications denied, no location, no playback and the default animation
  setting, the process used 0 and 12 CPU ticks in two 15-second static reader
  samples at 100 ticks per second. Android showed a screen wake lock while
  reading. Four seconds after Home, the screen hold was gone. The next 15 seconds
  added zero process CPU ticks. This short check cannot rule out periodic work,
  notification alarms or battery drain on hardware.
- Two swipe attempts stayed on page 77. The automated retention test covers
  30 page visits. Long physical-device sessions still need the checks above.
  Android frame diagnostics returned too few frames to support an FPS claim.
