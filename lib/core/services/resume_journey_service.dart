import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ActiveMode { reading, listening, mushaf, qcf }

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

  // QCF
  static const _keyQcfLastSurah = 'resume_qcf_last_surah';
  static const _keyQcfLastAyah = 'resume_qcf_last_ayah';

  // Listening
  static const _keyListeningSurah = 'resume_listening_last_surah';
  static const _keyListeningAyah = 'resume_listening_last_ayah';
  static const _keyListeningPosition = 'resume_listening_position';

  // Core Method: Save Progress for Reading Session
  Future<void> saveReadingProgress(int surah, int ayah) async {
    dev.log('💾 Saving Reading Progress: Surah $surah, Ayah $ayah');
    await _prefs.setInt(_keyReadingLastSurah, surah);
    await _prefs.setInt(_keyReadingLastAyah, ayah);
    await _prefs.setString(_keyLastActiveMode, ActiveMode.reading.name);
    notifyListeners();
  }

  // Core Method: Save Progress for Mushaf Mode
  Future<void> saveMushafProgress(int surah, int ayah) async {
    dev.log('💾 Saving Mushaf Progress: Surah $surah, Ayah $ayah');
    await _prefs.setInt(_keyMushafLastSurah, surah);
    await _prefs.setInt(_keyMushafLastAyah, ayah);
    await _prefs.setString(_keyLastActiveMode, ActiveMode.mushaf.name);
    notifyListeners();
  }

  // Core Method: Save Progress for QCF Mushaf
  Future<void> saveQcfProgress(int surah, int ayah) async {
    dev.log('💾 Saving QCF Progress: Surah $surah, Ayah $ayah');
    await _prefs.setInt(_keyQcfLastSurah, surah);
    await _prefs.setInt(_keyQcfLastAyah, ayah);
    await _prefs.setString(_keyLastActiveMode, ActiveMode.qcf.name);
    notifyListeners();
  }

  // Core Method: Save Progress for Listening Mode
  Future<void> saveListeningProgress({
    required int surah,
    required int ayah,
    int? positionSeconds,
  }) async {
    dev.log(
      '💾 Saving Listening Progress: Surah $surah, Ayah $ayah, Position: $positionSeconds',
    );
    await _prefs.setInt(_keyListeningSurah, surah);
    await _prefs.setInt(_keyListeningAyah, ayah);
    if (positionSeconds != null) {
      await _prefs.setInt(_keyListeningPosition, positionSeconds);
    }
    await _prefs.setString(_keyLastActiveMode, ActiveMode.listening.name);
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

  int? get qcfLastSurah => _prefs.getInt(_keyQcfLastSurah);
  int? get qcfLastAyah => _prefs.getInt(_keyQcfLastAyah);

  int? get listeningLastSurah => _prefs.getInt(_keyListeningSurah);
  int? get listeningLastAyah => _prefs.getInt(_keyListeningAyah);
  int? get listeningPosition => _prefs.getInt(_keyListeningPosition);
}
