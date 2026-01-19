import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:equatable/equatable.dart';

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
  });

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
  }) {
    return AudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      currentSurahName: currentSurahName ?? this.currentSurahName,
      currentSurahNameArabic: currentSurahNameArabic ?? this.currentSurahNameArabic,
      reciterName: reciterName ?? this.reciterName,
      audioUrl: audioUrl ?? this.audioUrl,
      hasAudio: hasAudio ?? this.hasAudio,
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
      ];
}

/// Global audio cubit that manages audio playback across the entire app
class AudioCubit extends Cubit<AudioState> {
  final AudioPlayer _player = AudioPlayer();
  
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  AudioPlayer get player => _player;

  AudioCubit() : super(const AudioState()) {
    _init();
  }

  void _init() {
    // Listen to player state changes
    _playerStateSubscription = _player.playerStateStream.listen((playerState) {
      emit(state.copyWith(
        isPlaying: playerState.playing,
        isLoading: playerState.processingState == ProcessingState.loading ||
            playerState.processingState == ProcessingState.buffering,
      ));
    });

    // Listen to position changes
    _positionSubscription = _player.positionStream.listen((position) {
      emit(state.copyWith(position: position));
    });

    // Listen to duration changes
    _durationSubscription = _player.durationStream.listen((duration) {
      emit(state.copyWith(duration: duration));
    });
  }

  /// Load and optionally play a surah
  Future<bool> loadSurah({
    required String audioUrl,
    required int surahNumber,
    required String surahName,
    required String surahNameArabic,
    required String reciterName,
    bool autoPlay = false,
  }) async {
    try {
      emit(state.copyWith(
        isLoading: true,
        currentSurahNumber: surahNumber,
        currentSurahName: surahName,
        currentSurahNameArabic: surahNameArabic,
        reciterName: reciterName,
        audioUrl: audioUrl,
        hasAudio: true,
      ));

      await _player.setUrl(audioUrl);
      
      emit(state.copyWith(
        isLoading: false,
        duration: _player.duration,
      ));

      if (autoPlay) {
        await _player.play();
      }

      return true;
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      return false;
    }
  }

  /// Play audio
  Future<void> play() async {
    if (state.audioUrl != null) {
      await _player.play();
    }
  }

  /// Pause audio
  Future<void> pause() async {
    await _player.pause();
  }

  /// Toggle play/pause
  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await pause();
    } else {
      await play();
    }
  }

  /// Stop audio
  Future<void> stop() async {
    await _player.stop();
    emit(state.copyWith(
      isPlaying: false,
      position: Duration.zero,
      hasAudio: false,
    ));
  }

  /// Seek to position
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  /// Seek forward by seconds
  Future<void> seekForward([int seconds = 10]) async {
    final newPosition = state.position + Duration(seconds: seconds);
    final maxPosition = state.duration ?? Duration.zero;
    await seek(newPosition > maxPosition ? maxPosition : newPosition);
  }

  /// Seek backward by seconds
  Future<void> seekBackward([int seconds = 10]) async {
    final newPosition = state.position - Duration(seconds: seconds);
    await seek(newPosition < Duration.zero ? Duration.zero : newPosition);
  }

  @override
  Future<void> close() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _player.dispose();
    return super.close();
  }
}
