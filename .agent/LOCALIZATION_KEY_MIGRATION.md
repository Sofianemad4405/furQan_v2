# Localization Key Migration Map

This document maps old nested keys to new flat keys for the entire Flutter app.

## Settings
- `settings.title` → `settings_title`
- `settings.subtitle` → `settings_subtitle`
- `settings.signOut` → `settings_sign_out`
- `settings.tabs.general` → `settings_tabs_general`
- `settings.tabs.liked` → `settings_tabs_liked`
- `settings.small` → `settings_small`
- `settings.medium` → `settings_medium`
- `settings.large` → `settings_large`
- `settings.amiri` → `settings_amiri`
- `settings.quickActions.likedAyahs` → `settings_quick_actions_liked_ayahs`
- `settings.quickActions.feedback` → `settings_quick_actions_feedback`
- `settings.quickActions.rateApp` → `settings_quick_actions_rate_app`
- `settings.quickActions.privacy` → `settings_quick_actions_privacy`
- `settings.quickActions.about` → `settings_quick_actions_about`
- `settings.sections.appearance.title` → `settings_appearance_title`
- `settings.sections.appearance.theme` → `settings_appearance_theme`
- `settings.sections.appearance.lightMode` → `settings_appearance_light_mode`
- `settings.sections.appearance.darkMode` → `settings_appearance_dark_mode`
- `settings.sections.appearance.autoMode` → `settings_appearance_auto_mode`
- `settings.sections.appearance.fontSize` → `settings_appearance_font_size`
- `settings.sections.appearance.arabicFont` → `settings_appearance_arabic_font`
- `settings.sections.appearance.scheherazade` → `settings_appearance_scheherazade`
- `settings.sections.audioLanguage.title` → `settings_audio_language_title`
- `settings.sections.audioLanguage.defaultReciter` → `settings_audio_language_default_reciter`
- `settings.sections.audioLanguage.interfaceLanguage` → `settings_audio_language_interface_language`
- `settings.sections.audioLanguage.autoPlayNext` → `settings_audio_language_auto_play_next`
- `settings.sections.audioLanguage.showTranslation` → `settings_audio_language_show_translation`
- `settings.sections.notifications.title` → `settings_notifications_title`
- `settings.sections.notifications.prayerReminders` → `settings_notifications_prayer_reminders`
- `settings.sections.notifications.readingReminders` → `settings_notifications_reading_reminders`
- `settings.sections.notifications.challengeUpdates` →  `settings_notifications_challenge_updates`

## Reading
- `reading.readingMode` → `reading_reading_mode`
- `reading.listeningMode` → `reading_listening_mode`
- `reading.read CompleteSurah` → `reading_read_complete_surah`
- `reading.immerse` → `reading_immerse`
- `reading.selectSurah` → `reading_select_surah`
- `reading.selectReciter` → `reading_select_reciter`
- `reading.previousSurah` → `reading_previous_surah`
- `reading.nextSurah` → `reading_next_surah`
- `reading.back15s` → `reading_back_15s`
- `reading.forward15s` → `reading_forward_15s`
- `reading.readingTime` → `reading_reading_time`
- `reading.ayahsRead` → `reading_ayahs_read`
- `reading.hasanat` → `reading_hasanat`
- `reading.tafsir` → `reading_tafsir`
- `reading.tafsirAyah` → `reading_tafsir_ayah`
- `reading.exploreTafsir` → `reading_explore_tafsir`
- `reading.tafsirsAvailable` → `reading_tafsirs_available`
- `reading.noTafsir` → `reading_no_tafsir`
- `reading.translateNotFound` → `reading_translate_not_found`
- `reading.ayahNotFound` → `reading_ayah_not_found`
- `reading.previous` → `reading_previous`
- `reading.next` → `reading_next`

## Quran
- `quran.ayah` → `quran_ayah`
- `quran.surah` → `quran_surah`
- `quran.verse` → `quran_verse`

## Stats
- `stats.hasanat` → `stats_hasanat`
- `stats.surahs` → `stats_surahs`
- `stats.completed` → `stats_completed`
- `stats.achievements` → `stats_achievements`
- `stats.currentStreak` → `stats_current_streak`
- `stats.challenges` → `stats_challenges`

## Challenges
- `challenges.title` → `challenges_title`
- `challenges.days` → `challenges_days`
- `challenges.descriptions.*` → `challenges_description_*`

## Prayer
- `prayer.minutes` → `prayer_minutes`
- `prayer.fajr` → `prayer_fajr`
- `prayer.dhuhr` → `prayer_dhuhr`
- `prayer.asr` → `prayer_asr`
- `prayer.maghrib` → `prayer_maghrib`
- `prayer.isha` → `prayer_isha`

## Duaas
- `duaas.reward` → `duaas_reward`
- `duaas.categories.*` → `duaas_category_*`

## Common Pattern
All nested keys follow this pattern:
- Dot notation (`.`) → Underscore (`_`)
- camelCase → snake_case
- Nested objects → Flat keys with prefixes

Example:
`settings.sections.appearance.lightMode` becomes `settings_appearance_light_mode`
