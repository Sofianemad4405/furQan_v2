import 'package:equatable/equatable.dart';

/// Type of audio content being played
enum AudioType { quran, tafsir, adhkar }

/// State for the global audio player
class AudioState extends Equatable {
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration? duration;
  final int currentSurahNumber;
  final String currentSurahName;
  final String currentSurahNameArabic;
  final String reciterName;
  final String? audioUrl;
  final bool hasAudio;
  // For skip functionality
  final int? reciterId;
  final int? moshafId;
  final String? moshafServer;
  // Audio type (quran or tafsir)
  final AudioType audioType;
  // Tafsir-specific: audio title (lesson name)
  final String? tafsirTitle;
  // Adhkar-specific
  final String? adhkarTitle;
  final String? adhkarCategory;

  // Last played Surah info (persisted)
  final int? lastPlayedSurahNumber;
  final String? lastPlayedSurahName;
  final String? lastPlayedSurahNameArabic;
  final String? lastReciterName;
  final int? lastReciterId;
  final String? lastMoshafServer;
  final int? lastMoshafId;
  final String? lastAudioUrl;

  const AudioState({
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration,
    this.currentSurahNumber = 0,
    this.currentSurahName = '',
    this.currentSurahNameArabic = '',
    this.reciterName = '',
    this.audioUrl,
    this.hasAudio = false,
    this.reciterId,
    this.moshafId,
    this.moshafServer,
    this.audioType = AudioType.quran,
    this.tafsirTitle,
    this.adhkarTitle,
    this.adhkarCategory,
    this.lastPlayedSurahNumber,
    this.lastPlayedSurahName,
    this.lastPlayedSurahNameArabic,
    this.lastReciterName,
    this.lastReciterId,
    this.lastMoshafServer,
    this.lastMoshafId,
    this.lastAudioUrl,
  });

  /// Keep only the recording the mini player can resume.
  AudioState get stopped => AudioState(
    lastPlayedSurahNumber: lastPlayedSurahNumber,
    lastPlayedSurahName: lastPlayedSurahName,
    lastPlayedSurahNameArabic: lastPlayedSurahNameArabic,
    lastReciterName: lastReciterName,
    lastReciterId: lastReciterId,
    lastMoshafServer: lastMoshafServer,
    lastMoshafId: lastMoshafId,
    lastAudioUrl: lastAudioUrl,
  );

  AudioState copyWith({
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    int? currentSurahNumber,
    String? currentSurahName,
    String? currentSurahNameArabic,
    String? reciterName,
    String? audioUrl,
    bool? hasAudio,
    int? reciterId,
    int? moshafId,
    String? moshafServer,
    AudioType? audioType,
    String? tafsirTitle,
    String? adhkarTitle,
    String? adhkarCategory,
    int? lastPlayedSurahNumber,
    String? lastPlayedSurahName,
    String? lastPlayedSurahNameArabic,
    String? lastReciterName,
    int? lastReciterId,
    String? lastMoshafServer,
    int? lastMoshafId,
    String? lastAudioUrl,
  }) {
    return AudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      currentSurahName: currentSurahName ?? this.currentSurahName,
      currentSurahNameArabic:
          currentSurahNameArabic ?? this.currentSurahNameArabic,
      reciterName: reciterName ?? this.reciterName,
      audioUrl: audioUrl ?? this.audioUrl,
      hasAudio: hasAudio ?? this.hasAudio,
      reciterId: reciterId ?? this.reciterId,
      moshafId: moshafId ?? this.moshafId,
      moshafServer: moshafServer ?? this.moshafServer,
      audioType: audioType ?? this.audioType,
      tafsirTitle: tafsirTitle ?? this.tafsirTitle,
      adhkarTitle: adhkarTitle ?? this.adhkarTitle,
      adhkarCategory: adhkarCategory ?? this.adhkarCategory,
      lastPlayedSurahNumber:
          lastPlayedSurahNumber ?? this.lastPlayedSurahNumber,
      lastPlayedSurahName: lastPlayedSurahName ?? this.lastPlayedSurahName,
      lastPlayedSurahNameArabic:
          lastPlayedSurahNameArabic ?? this.lastPlayedSurahNameArabic,
      lastReciterName: lastReciterName ?? this.lastReciterName,
      lastReciterId: lastReciterId ?? this.lastReciterId,
      lastMoshafServer: lastMoshafServer ?? this.lastMoshafServer,
      lastMoshafId: lastMoshafId ?? this.lastMoshafId,
      lastAudioUrl: lastAudioUrl ?? this.lastAudioUrl,
    );
  }

  @override
  List<Object?> get props => [
    isPlaying,
    isLoading,
    position,
    duration,
    currentSurahNumber,
    currentSurahName,
    currentSurahNameArabic,
    reciterName,
    audioUrl,
    hasAudio,
    reciterId,
    moshafId,
    moshafServer,
    audioType,
    tafsirTitle,
    adhkarTitle,
    adhkarCategory,
    lastPlayedSurahNumber,
    lastPlayedSurahName,
    lastPlayedSurahNameArabic,
    lastReciterName,
    lastReciterId,
    lastMoshafServer,
    lastMoshafId,
    lastAudioUrl,
  ];
}
