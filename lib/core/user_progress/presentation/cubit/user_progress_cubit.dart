import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:furqan/core/user_progress/domain/user_progress_repo.dart';
import 'user_progress_state.dart';

class UserProgressCubit extends Cubit<UserProgressState> {
  UserProgressCubit(this._repo) : super(const UserProgressState()) {
    _watchProgress();
  }

  final UserProgressRepository _repo;
  StreamSubscription? _progressSubscription;

  void _watchProgress() {
    _progressSubscription?.cancel();
    _progressSubscription = _repo.watchUserProgress().listen(
      (progress) {
        emit(state.copyWith(progress: progress, isLoading: false));
      },
      onError: (e) {
        log('🔴 Error watching user progress: $e');
      },
    );
  }

  /// Initial load
  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(isLoading: true));
    try {
      final progress = await _repo.getUserProgress();
      if (isClosed) return;
      emit(state.copyWith(progress: progress, isLoading: false));

      // Log user progress on load
      log('📊 [UserProgress] ═══════════════════════════════════════');
      log('📊 userId: ${progress.userId}');
      log('📊 surahsReadIds: ${progress.surahsReadIds.length} surahs');
      log('📊 surahsListenedIds: ${progress.surahsListenedIds.length} surahs');
      log('📊 duasAndAzkar: ${progress.duasAndAzkar}');
      log('📊 ahadithRead: ${progress.ahadithRead}');
      log('📊 readingTime: ${progress.readingTime} minutes');
      log('📊 listeningMinutes: ${progress.listeningMinutes} minutes');
      log('📊 currentStreak: ${progress.currentStreak}');
      log('📊 bestStreak: ${progress.bestStreak}');
      log('📊 lastActivityDate: ${progress.lastActivityDate}');
      log(
        '📊 ayahsRead: ${progress.ayahsRead.entries.fold<int>(0, (sum, e) => sum + e.value.length)} ayahs',
      );
      log('📊 ═══════════════════════════════════════════════════════');
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error loading user progress: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(error: errorMessage, isLoading: false));
    }
  }

  /// Record reading an ayah
  Future<void> readAyah({
    required int surahId,
    required int ayahId,
    required int lettersCount,
  }) async {
    try {
      log(
        '🟡 [UserProgressCubit.readAyah] surah: $surahId, ayah: $ayahId, letters: $lettersCount',
      );
      await _repo.applyUserActivity(
        activityType: 'read_ayah',
        payload: ReadAyahPayload(
          surahId: surahId,
          ayahId: ayahId,
          lettersCount: lettersCount,
        ),
      );
    } catch (e) {
      log('🔴 Error recording ayah read: $e');
    }
  }

  /// Record reading multiple ayahs (batch)
  Future<void> readAyahs(List<ReadAyahPayload> ayahs) async {
    if (ayahs.isEmpty) return;
    try {
      log('🟡 [UserProgressCubit.readAyahs] count: ${ayahs.length}');
      await _repo.reportAyahsRead(ayahs);
    } catch (e) {
      log('🔴 Error recording ayahs batch read: $e');
    }
  }

  /// Record finishing a surah
  Future<void> finishSurah({required int surahId}) async {
    try {
      log('🟡 [UserProgressCubit.finishSurah] surah: $surahId');
      await _repo.applyUserActivity(
        activityType: 'finish_surah',
        payload: FinishSurahPayload(surahId: surahId),
      );
    } catch (e) {
      log('🔴 Error recording surah completion: $e');
    }
  }

  /// Record zikr/azkar/dua completion (merged tracking)
  Future<void> recordDuasAndAzkar({required int count}) async {
    try {
      log('🟡 [UserProgressCubit.recordDuasAndAzkar] count: $count');
      await _repo.applyUserActivity(
        activityType: 'zikr', // Will trigger _handleDuasAndAzkar
        payload: CountPayload(count: count),
      );
    } catch (e) {
      log('🔴 Error recording duas/azkar: $e');
    }
  }

  /// Record reading time
  Future<void> recordReadingTime({required double minutes}) async {
    if (minutes <= 0) return;
    try {
      log('🟡 [UserProgressCubit.recordReadingTime] minutes: $minutes');
      await _repo.applyUserActivity(
        activityType: 'reading_time',
        payload: ReadingTimePayload(minutes: minutes),
      );
    } catch (e) {
      log('🔴 Error recording reading time: $e');
    }
  }

  /// Record listening time
  Future<void> recordListeningTime({
    required double minutes,
    required int surahId,
    required String reciterName,
  }) async {
    if (minutes <= 0) return;
    try {
      log(
        '🟡 [UserProgressCubit.recordListeningTime] minutes: $minutes, surah: $surahId, reciter: $reciterName',
      );
      await _repo.applyUserActivity(
        activityType: 'listening_time',
        payload: ListeningTimePayload(
          minutes: minutes,
          surahId: surahId,
          reciterName: reciterName,
        ),
      );
    } catch (e) {
      log('🔴 Error recording listening time: $e');
    }
  }

  /// Record hadith read.
  ///
  /// When [bookName] and [hadithId] are provided, this marks a specific hadith
  /// as read and increments counters only on first-time reads.
  Future<void> recordHadithRead({String? bookName, int? hadithId}) async {
    try {
      if (bookName != null && hadithId != null) {
        final wasNewRead = await _repo.markHadithAsRead(
          bookName: bookName,
          hadithId: hadithId,
        );
        log(
          '🟡 [UserProgressCubit.recordHadithRead] key=$bookName:$hadithId new=$wasNewRead',
        );
        return;
      }

      log(
        '🟡 [UserProgressCubit.recordHadithRead] incrementing ahadithRead by 1',
      );
      await _repo.applyUserActivity(
        activityType: 'hadith_read',
        payload: CountPayload(count: 1),
      );
    } catch (e) {
      log('🔴 Error recording hadith read: $e');
    }
  }

  Future<bool> isHadithRead({
    required String bookName,
    required int hadithId,
  }) async {
    try {
      return await _repo.isHadithRead(bookName: bookName, hadithId: hadithId);
    } catch (e) {
      log('🔴 Error checking hadith read state: $e');
      return false;
    }
  }

  /// Reset cubit state for logout/account switch
  void reset() {
    _progressSubscription?.cancel();
    emit(const UserProgressState());
  }

  @override
  Future<void> close() {
    _progressSubscription?.cancel();
    return super.close();
  }
}
