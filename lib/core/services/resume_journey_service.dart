import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ActiveMode { reading, listening, mushaf, qcf, khatmah }

class ResumeJourneyService extends ChangeNotifier {
  final SharedPreferences _prefs;

  ResumeJourneyService(this._prefs);

  static const _keyLastActiveMode = 'resume_last_active_mode';

  // Reading
  static const _keyReadingLastSurah = 'resume_reading_last_surah';
  static const _keyReadingLastAyah = 'resume_reading_last_ayah';

  // Mushaf Text
  static const _keyMushafLastSurah = 'resume_mushaf_last_surah';
  static const _keyMushafLastAyah = 'resume_mushaf_last_ayah';
  static const _keyMushafLastPageIndex = 'resume_mushaf_last_page_index';
  static const _keyMushafScrollOffset = 'resume_mushaf_scroll_offset';

  // QCF
  static const _keyQcfLastSurah = 'resume_qcf_last_surah';
  static const _keyQcfLastAyah = 'resume_qcf_last_ayah';
  static const _keyQcfLastPage = 'resume_qcf_last_page';

  // Listening
  static const _keyListeningSurah = 'resume_listening_last_surah';
  static const _keyListeningAyah = 'resume_listening_last_ayah';
  static const _keyListeningReciterId = 'resume_listening_reciter_id';
  static const _keyListeningMoshafId = 'resume_listening_moshaf_id';
  // Milliseconds for precise seeking (old seconds key kept for migration)
  static const _keyListeningPositionMs = 'resume_listening_position_ms';
  // Deprecated: kept for backward compatibility only
  static const _keyListeningPosition = 'resume_listening_position';

  // Khatmah viewer
  static const _keyKhatmahCurrentPage = 'resume_khatmah_current_page';
  static const _keyKhatmahStartPage = 'resume_khatmah_start_page';
  static const _keyKhatmahEndPage = 'resume_khatmah_end_page';

  // Core Method: Save Progress for Reading Session
  Future<void> saveReadingProgress(int surah, int ayah) async {
    dev.log('💾 Saving Reading Progress: Surah $surah, Ayah $ayah');
    await _prefs.setInt(_keyReadingLastSurah, surah);
    await _prefs.setInt(_keyReadingLastAyah, ayah);
    await _prefs.setString(_keyLastActiveMode, ActiveMode.reading.name);
    notifyListeners();
  }

  // Core Method: Save Progress for Mushaf Mode
  Future<void> saveMushafProgress(
    int surah,
    int ayah, {
    int? pageIndex,
    double? scrollOffset,
  }) async {
    dev.log('💾 Saving Mushaf Progress: Surah $surah, Ayah $ayah');
    await _prefs.setInt(_keyMushafLastSurah, surah);
    await _prefs.setInt(_keyMushafLastAyah, ayah);
    if (pageIndex != null) {
      await _prefs.setInt(_keyMushafLastPageIndex, pageIndex);
    }
    if (scrollOffset != null) {
      await _prefs.setDouble(_keyMushafScrollOffset, scrollOffset);
    }
    await _prefs.setString(_keyLastActiveMode, ActiveMode.mushaf.name);
    notifyListeners();
  }

  // Core Method: Save Progress for QCF Mushaf
  Future<void> saveQcfProgress(int surah, int ayah, {int? pageNumber}) async {
    dev.log(
      '💾 Saving QCF Progress: Surah $surah, Ayah $ayah, Page $pageNumber',
    );
    await _prefs.setInt(_keyQcfLastSurah, surah);
    await _prefs.setInt(_keyQcfLastAyah, ayah);
    if (pageNumber != null) {
      await _prefs.setInt(_keyQcfLastPage, pageNumber.clamp(1, 604));
    }
    await _prefs.setString(_keyLastActiveMode, ActiveMode.qcf.name);
    notifyListeners();
  }

  // Core Method: Save Progress for Listening Mode
  // [positionMs] is the preferred high-precision position in milliseconds.
  // [positionSeconds] is kept for backward compat; ignored when positionMs is provided.
  Future<void> saveListeningProgress({
    required int surah,
    required int ayah,
    int? positionMs,
    int? positionSeconds, // deprecated – will be removed in a future version
    int? reciterId,
    int? moshafId,
  }) async {
    final ms =
        positionMs ?? (positionSeconds != null ? positionSeconds * 1000 : null);
    dev.log(
      '💾 Saving Listening Progress: Surah $surah, Ayah $ayah, PositionMs: $ms',
    );
    await _prefs.setInt(_keyListeningSurah, surah);
    await _prefs.setInt(_keyListeningAyah, ayah);
    if (ms != null) {
      await _prefs.setInt(_keyListeningPositionMs, ms);
      // Also persist legacy seconds key so older builds can still read it
      await _prefs.setInt(_keyListeningPosition, ms ~/ 1000);
    }
    if (reciterId != null) {
      await _prefs.setInt(_keyListeningReciterId, reciterId);
    }
    if (moshafId != null) await _prefs.setInt(_keyListeningMoshafId, moshafId);
    await _prefs.setString(_keyLastActiveMode, ActiveMode.listening.name);
    notifyListeners();
  }

  // Core Method: Save Progress for Khatmah Viewer
  Future<void> saveKhatmahProgress({
    required int currentPage,
    required int startPage,
    required int endPage,
  }) async {
    dev.log(
      '💾 Saving Khatmah Progress: page $currentPage ($startPage–$endPage)',
    );
    await _prefs.setInt(_keyKhatmahCurrentPage, currentPage);
    await _prefs.setInt(_keyKhatmahStartPage, startPage);
    await _prefs.setInt(_keyKhatmahEndPage, endPage);
    await _prefs.setString(_keyLastActiveMode, ActiveMode.khatmah.name);
    notifyListeners();
  }

  // Getters
  ActiveMode? get lastActiveMode {
    final modeString = _prefs.getString(_keyLastActiveMode);
    if (modeString == null) return null;
    return ActiveMode.values.firstWhere(
      (e) => e.name == modeString,
      orElse: () => ActiveMode.reading, // Fallback
    );
  }

  int? get readingLastSurah => _prefs.getInt(_keyReadingLastSurah);
  int? get readingLastAyah => _prefs.getInt(_keyReadingLastAyah);

  int? get mushafLastSurah => _prefs.getInt(_keyMushafLastSurah);
  int? get mushafLastAyah => _prefs.getInt(_keyMushafLastAyah);
  int? get mushafLastPageIndex => _prefs.getInt(_keyMushafLastPageIndex);
  double? get mushafScrollOffset => _prefs.getDouble(_keyMushafScrollOffset);

  int? get qcfLastSurah => _prefs.getInt(_keyQcfLastSurah);
  int? get qcfLastAyah => _prefs.getInt(_keyQcfLastAyah);
  int? get qcfLastPage {
    final page = _prefs.getInt(_keyQcfLastPage);
    if (page == null || page < 1 || page > 604) return null;
    return page;
  }

  bool get hasQcfProgress => qcfLastPage != null || qcfLastSurah != null;

  int? get khatmahCurrentPage => _prefs.getInt(_keyKhatmahCurrentPage);
  int? get khatmahStartPage => _prefs.getInt(_keyKhatmahStartPage);
  int? get khatmahEndPage => _prefs.getInt(_keyKhatmahEndPage);

  int? get listeningLastSurah => _prefs.getInt(_keyListeningSurah);
  int? get listeningLastAyah => _prefs.getInt(_keyListeningAyah);
  int? get listeningReciterId => _prefs.getInt(_keyListeningReciterId);
  int? get listeningMoshafId => _prefs.getInt(_keyListeningMoshafId);

  /// Saved position in **milliseconds** — prefer this over [listeningPosition].
  /// Falls back to the legacy seconds key (×1000) if the ms key is absent.
  /// Position for a newly opened listening session. Older installs stored
  /// per-surah seconds as either text or an integer.
  Duration listeningStart(int surah, {required bool fromResume}) {
    if (fromResume) {
      if (listeningLastSurah != surah) return Duration.zero;
      final milliseconds = listeningPositionMs ?? 0;
      return milliseconds > 0
          ? Duration(milliseconds: milliseconds)
          : Duration.zero;
    }
    final value = _prefs.get('surah_${surah}_position');
    final seconds = value is int ? value : int.tryParse('$value') ?? 0;
    return seconds > 0 ? Duration(seconds: seconds) : Duration.zero;
  }

  int? get listeningPositionMs {
    final ms = _prefs.getInt(_keyListeningPositionMs);
    if (ms != null) return ms;
    // Migrate from old seconds-based key
    final secs = _prefs.getInt(_keyListeningPosition);
    return secs != null ? secs * 1000 : null;
  }

  /// Deprecated: use [listeningPositionMs] divided by 1000 where seconds are needed.
  int? get listeningPosition => _prefs.getInt(_keyListeningPosition);
}
