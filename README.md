# FurQan

Quran, prayer times, azkar and hadith app, built with Flutter.

## Setup

- Flutter 3.38.x (tested with 3.38.10). Newer Flutter releases need Gradle 9.3+, and the
  Android build here still uses Gradle 8.12.
- JDK 17 or 21, Android SDK with platform 36.
- On Linux, the Quran database tests need SQLite's shared library
  (`libsqlite3-dev` on Debian/Ubuntu or `sqlite-devel` on Fedora).

```sh
flutter pub get
flutter analyze
flutter test
flutter run            # on a connected Android phone
```

Release builds read signing keys from `android/key.properties` (not in git).

Notifications, the adhan, the home-screen widget and the qibla compass need a real device;
an emulator or desktop build does not exercise them properly.

## Layout

- `lib/app/` app shell and routing
- `lib/core/` shared services, DI (`core/di/get_it_service.dart`), theme, widgets
- `lib/features/<feature>/` one folder per feature, split into `data/`, `domain/`,
  `presentation/`
- `scripts/` one-off asset and data tools; run them from the repository root
- `docs/` architecture and feature notes (`docs/architecture.md` is the overview)
