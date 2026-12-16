import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/features/listening/domain/entities/moshaf.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/presentation/screens/recitation_selection.dart';
import 'package:furqan/features/listening/presentation/screens/reciter_selection.dart';
import 'package:furqan/features/listening/presentation/widgets/surah_lyrics_view.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source_impl.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/widgets/sheets/surah_selection_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

class ListeningSessionScreen extends StatefulWidget {
  /// Surah number (1-114)
  final int surahNumber;

  /// Surah name in English
  final String surahName;

  /// Surah name in Arabic
  final String surahNameArabic;

  /// Revelation place (Meccan/Medinan)
  final String revelationPlace;

  /// Total number of ayahs
  final int totalAyahs;

  /// Optional: Pre-selected reciter (when coming from reciter selection flow)
  final Reciter? initialReciter;

  /// Optional: Pre-selected moshaf (when coming from recitation selection flow)
  final Moshaf? initialMoshaf;

  /// Whether to continue the current session if it matches (e.g. from mini player)
  final bool shouldContinueSession;

  /// Whether we are resuming from a saved journey
  final bool fromResume;

  const ListeningSessionScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.surahNameArabic,
    required this.revelationPlace,
    required this.totalAyahs,
    this.initialReciter,
    this.initialMoshaf,
    this.shouldContinueSession = false,
    this.fromResume = false,
  });

  @override
  State<ListeningSessionScreen> createState() => _ListeningSessionScreenState();
}

class _ListeningSessionScreenState extends State<ListeningSessionScreen>
    with TickerProviderStateMixin {
  // Use global audio cubit
  AudioCubit get _audioCubit => context.read<AudioCubit>();

  /// Check if player is available and playing
  bool get _isPlayerPlaying => _audioCubit.player?.playing ?? false;
  final _dataSource = sl<RecitersDataSource>();

  // Current state
  int _currentSurahNumber = 1;
  String _currentSurahName = '';
  String _currentSurahNameArabic = '';
  String _currentRevelationPlace = '';
  int _currentTotalAyahs = 0;

  // Audio state
  Duration? _currentSurahDuration;
  Duration _currentPosition = Duration.zero;

  // Reciter state
  Reciter? _selectedReciter;
  Moshaf? _selectedMoshaf;
  bool _isLoading = false; // Changed to false - no loading state on init
  bool _isDefaultReciter = false;
  List<SurahMeta> _surahs = [];

  // Tracking listening time
  Timer? _trackingTimer;
  int _secondsListened = 0;
  int _lastReportedSeconds = 0;

  // Animation for surahNo
  late AnimationController _surahNoAnimationController;
  late Animation<double> _surahNoSlideAnimation;

  // Animation for set as default button
  late AnimationController _defaultButtonAnimController;
  late Animation<double> _defaultButtonScaleAnimation;

  // Stream subscription to listen for AudioCubit state changes (surah changes from media controls)
  StreamSubscription<AudioState>? _audioCubitSubscription;
  final prefs = sl<Prefs>();

  // Download state
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  bool _isCurrentSurahDownloaded = false;
  final _downloadService = SurahDownloadService.instance;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    log("this is the default reciter ${prefs.listeningModeDefaultReciter}");
    _initializeState();
    _initializeAnimation();
    _fetchSurahs();
    _startTrackingTimer();
    _checkIfSurahDownloaded();

    // Sync download state immediately
    _downloadService.singleState.addListener(_onSingleStateChanged);
    _onSingleStateChanged();

    log("anansasann ${widget.initialReciter}");

    // Setup player listeners after first frame (when context is available)
    // Setup player listeners after first frame (when context is available)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // If NOT continuing a session (default), stop everything for a fresh start
      if (!widget.shouldContinueSession) {
        await _audioCubit.stop();
        await _audioCubit.resetState();
        GlobalAudioManager().stopAll();
      }

      _setupPlayerListeners();

      // Check if audio is already playing for this surah - sync from AudioCubit
      // ONLY if we are continuing a session or if the reset didn't happen (safeguard)
      final audioState = _audioCubit.state;
      if (widget.shouldContinueSession &&
          audioState.hasAudio &&
          audioState.audioType == AudioType.quran &&
          audioState.currentSurahNumber == widget.surahNumber) {
        log(
          '🎵 Audio already playing for surah ${widget.surahNumber}, syncing from AudioCubit',
        );
        await _syncFromAudioCubitState(audioState);
        return;
      }

      // DON'T reset state here - it causes issues when coming from mini player
      // The loadSurah method will handle state properly

      // If initial reciter and moshaf are provided, use them directly
      if (widget.initialReciter != null && widget.initialMoshaf != null) {
        log("koko ana here");
        setState(() {
          _selectedReciter = widget.initialReciter;
          _selectedMoshaf = widget.initialMoshaf;
        });
        await _loadAudio();
        await _checkIfDefault();
      } else {
        log("ana msh hna");
        await _loadSavedReciter();
      }
    });

    log("anannn ${widget.initialReciter?.name}");

    log("this is the surah name in arabic $_currentSurahNameArabic");
  }

  /// Sync the UI from an existing AudioCubit session (e.g., when coming from mini player)
  Future<void> _syncFromAudioCubitState(AudioState audioState) async {
    try {
      // Get reciter and moshaf from the stored IDs in AudioState
      if (audioState.reciterId != null) {
        final reciter = await _dataSource.getReciterById(audioState.reciterId!);
        if (reciter != null) {
          Moshaf? moshaf;
          if (audioState.moshafId != null) {
            moshaf = reciter.moshafList
                .where((m) => m.id == audioState.moshafId)
                .firstOrNull;
          }

          if (mounted) {
            setState(() {
              _selectedReciter = reciter;
              _selectedMoshaf = moshaf ?? reciter.moshafList.firstOrNull;
              _currentPosition = audioState.position;
              _currentSurahDuration = audioState.duration;
              _isLoading = false;
            });
          }
          await _checkIfDefault();
          await _checkIfSurahDownloaded();
        }
      }
    } catch (e) {
      log('🔴 Error syncing from AudioCubit: $e');
    }
  }

  void _startTrackingTimer() {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPlayerPlaying) {
        if (mounted) {
          setState(() {
            _secondsListened++;
          });
          if (_secondsListened - _lastReportedSeconds >= 1) {
            _reportListeningActivity();
          }
          // Persist position every 10 s so ResumeJourneyScreen always sees a
          // current timestamp even before the screen is disposed.
          if (_secondsListened % 10 == 0) {
            _persistCurrentPosition();
          }
        }
      }
    });
  }

  void _onSingleStateChanged() {
    if (!mounted) return;
    final state = _downloadService.singleState.value;
    final previousIsDownloading = _isDownloading;

    final isCurrentSurahDownloading = state.isDownloading &&
        state.surahNumber == _currentSurahNumber &&
        state.reciterId == _selectedReciter?.id &&
        state.moshafId == _selectedMoshaf?.id;

    setState(() {
      _isDownloading = isCurrentSurahDownloading;
      _downloadProgress = isCurrentSurahDownloading ? state.progress : 0.0;
    });

    if (previousIsDownloading && !isCurrentSurahDownloading) {
      _checkIfSurahDownloaded();
    }
  }

  /// Fire-and-forget position save — safe to call from sync contexts.
  void _persistCurrentPosition() {
    final posMs =
        _audioCubit.player?.position.inMilliseconds ??
        _currentPosition.inMilliseconds;
    if (posMs <= 0) return;
    sl<ResumeJourneyService>().saveListeningProgress(
      surah: _currentSurahNumber,
      ayah: 1,
      positionMs: posMs,
      reciterId: _selectedReciter?.id,
      moshafId: _selectedMoshaf?.id,
    );
  }

  void _reportListeningActivity() {
    final diff = _secondsListened - _lastReportedSeconds;
    if (diff <= 0) return;

    _lastReportedSeconds = _secondsListened;
    final minutesToAdd = diff / 60.0;

    if (_selectedReciter != null) {
      try {
        sl<UserProgressCubit>().recordListeningTime(
          minutes: minutesToAdd,
          surahId: _currentSurahNumber,
          reciterName: _selectedReciter!.name,
        );
      } catch (e) {
        // Safe fail
      }
    }
  }

  Future<void> _fetchSurahs() async {
    final dataSource = ReadingLocalDataSourceImpl();
    final metaModels = await dataSource.getAllSurahMeta();
    if (mounted) {
      setState(() {
        _surahs = metaModels
            .map(
              (m) => SurahMeta(
                index: m.index,
                count: m.count,
                place: m.place,
                type: m.type,
                title: m.title,
                titleAr: m.titleAr,
                titleEn: m.titleEn,
              ),
            )
            .toList();
      });
    }
  }

  void _initializeState() {
    _currentSurahNumber = widget.surahNumber;
    _currentSurahName = widget.surahName;
    _currentSurahNameArabic = widget.surahNameArabic;
    _currentRevelationPlace = widget.revelationPlace;
    _currentTotalAyahs = widget.totalAyahs;
  }

  void _initializeAnimation() {
    _surahNoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _surahNoSlideAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _surahNoAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _surahNoAnimationController.repeat(reverse: true);

    // Default button animation (like button effect)
    _defaultButtonAnimController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _defaultButtonScaleAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
          TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
        ]).animate(
          CurvedAnimation(
            parent: _defaultButtonAnimController,
            curve: Curves.easeOut,
          ),
        );
  }

  void _setupPlayerListeners() {
    final player = _audioCubit.player;
    if (player == null) return;

    player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        // Mark current surah as completed when audio finishes
        context.read<UserProgressCubit>().finishSurah(
          surahId: _currentSurahNumber,
        );
        // Refresh home screen to reflect progress
        context.read<HomeCubit>().loadHome();
        // Check auto-play preference
        bool autoPlay = true;
        try {
          // Use safer access or default to true/false
          autoPlay = context.read<SettingsCubit>().state.preferences.autoPlay;
        } catch (_) {}

        if (autoPlay) {
          _nextSurah();
        }
      }
      if (mounted) setState(() {});
    });

    player.positionStream.listen((pos) {
      if (mounted) setState(() => _currentPosition = pos);
    });

    player.durationStream.listen((dur) {
      if (mounted) setState(() => _currentSurahDuration = dur);
    });

    player.playbackEventStream.listen(
      null,
      onError: (Object e, StackTrace st) {
        if (mounted) {
          _showErrorSnackbar('listening_playback_error'.tr());
        }
      },
    );

    // Listen to AudioCubit state changes to sync when surah changes from media controls
    _audioCubitSubscription = _audioCubit.stream.listen((audioState) {
      // Check if surah changed from media controls (skip next/previous)
      if (audioState.currentSurahNumber != 0 &&
          audioState.currentSurahNumber != _currentSurahNumber &&
          audioState.hasAudio) {
        _syncWithAudioCubit(audioState);
      }
    });
  }

  /// Check if current surah is downloaded
  Future<void> _checkIfSurahDownloaded() async {
    if (_selectedReciter == null || _selectedMoshaf == null) {
      if (mounted) {
        setState(() => _isCurrentSurahDownloaded = false);
      }
      return;
    }

    final isDownloaded = await _downloadService.isSurahDownloaded(
      surahNumber: _currentSurahNumber,
      reciterId: _selectedReciter!.id,
      moshafId: _selectedMoshaf!.id,
    );

    if (mounted) {
      setState(() => _isCurrentSurahDownloaded = isDownloaded);
    }
  }

  /// Download current surah for offline listening
  Future<void> _downloadCurrentSurah() async {
    if (_selectedReciter == null || _selectedMoshaf == null) {
      _showErrorSnackbar(
        context.locale.languageCode == 'ar'
            ? 'يرجى اختيار قارئ أولاً'
            : 'Please select a reciter first',
      );
      return;
    }

    if (_isDownloading) return;

    final audioUrl = _selectedMoshaf!.getSurahAudioUrl(_currentSurahNumber);
    if (audioUrl == null) {
      _showErrorSnackbar(
        context.locale.languageCode == 'ar'
            ? 'هذه السورة غير متوفرة'
            : 'This surah is not available',
      );
      return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    final filePath = await _downloadService.downloadSurah(
      audioUrl: audioUrl,
      surahNumber: _currentSurahNumber,
      reciterId: _selectedReciter!.id,
      moshafId: _selectedMoshaf!.id,
      reciterName: _selectedReciter!.name,
      surahName: _currentSurahName,
      // onProgress relies on _onSingleStateChanged globally now
    );

    if (mounted) {
      if (filePath != null) {
        _showSuccessSnackbar(
          context.locale.languageCode == 'ar'
              ? 'تم تحميل السورة بنجاح'
              : 'Surah downloaded successfully',
        );
      } else {
        _showErrorSnackbar(
          context.locale.languageCode == 'ar'
              ? 'فشل التحميل، يرجى المحاولة مرة أخرى'
              : 'Download failed, please try again',
        );
      }
    }
  }

  /// Download the current surah directly
  void _startCurrentSurahDownload() {
    if (_selectedReciter == null || _selectedMoshaf == null) {
      _showErrorSnackbar(
        context.locale.languageCode == 'ar'
            ? 'يرجى اختيار قارئ أولاً'
            : 'Please select a reciter first',
      );
      return;
    }
    if (_isDownloading) return;

    _downloadCurrentSurah();
  }

  /// Show an error snackbar with proper styling
  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    SnackBarHelper.showSnackBarOnce(
      context,
      message,
      content: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  /// Show a success snackbar with proper styling
  void _showSuccessSnackbar(String message) {
    if (!mounted) return;
    SnackBarHelper.showSnackBarOnce(
      context,
      message,
      content: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: const Color(0xFF059669),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> _checkIfDefault() async {
    final prefs = sl<Prefs>();
    final defaultReciterId = prefs.listeningModeDefaultReciter;
    if (mounted && _selectedReciter != null && _selectedMoshaf != null) {
      setState(() {
        _isDefaultReciter = _selectedReciter!.id == defaultReciterId;
      });
    }
  }

  Future<void> _loadSavedReciter() async {
    try {
      final prefs = sl<Prefs>();

      // Check for default reciter first
      int? targetReciterId = prefs.listeningModeDefaultReciter;
      int? targetMoshafId;

      if (widget.fromResume) {
        final savedReciterId = sl<ResumeJourneyService>().listeningReciterId;
        if (savedReciterId != null) {
          targetReciterId = savedReciterId;
          targetMoshafId = sl<ResumeJourneyService>().listeningMoshafId;
        }
      }

      final reciter = await _dataSource.getReciterById(targetReciterId);
      if (reciter != null && mounted) {
        setState(() {
          _selectedReciter = reciter;
        });

        // Set moshaf if we found a match
        if (targetMoshafId != null) {
          _selectedMoshaf = reciter.moshafList
              .where((m) => m.id == targetMoshafId)
              .firstOrNull;
        }

        // Fallback to first available moshaf
        if (_selectedMoshaf == null) {
          final availableMoshafs = reciter.getMoshafsWithSurah(
            _currentSurahNumber,
          );
          if (availableMoshafs.isNotEmpty) {
            _selectedMoshaf = availableMoshafs.first;
          }
        }

        if (_selectedMoshaf != null) {
          await _loadAudio();
          await _checkIfDefault();
        }
      }
    } catch (e) {
      debugPrint('Error loading saved reciter: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<bool> _loadAudio({int? surahNumber}) async {
    if (_selectedMoshaf == null) return false;

    final targetSurah = surahNumber ?? _currentSurahNumber;

    // Check if surah is downloaded first
    String? audioSource;
    bool isLocalFile = false;

    if (_selectedReciter != null) {
      final localPath = await _downloadService.getDownloadedSurahPath(
        surahNumber: targetSurah,
        reciterId: _selectedReciter!.id,
        moshafId: _selectedMoshaf!.id,
      );

      if (localPath != null) {
        audioSource = localPath;
        isLocalFile = true;
        debugPrint('Playing from local file: $localPath');
      }

      if (mounted) {
        setState(() {
          _isCurrentSurahDownloaded = localPath != null;
        });
      }
    }

    // Fall back to streaming URL if not downloaded
    if (audioSource == null) {
      audioSource = _selectedMoshaf!.getSurahAudioUrl(targetSurah);
      if (audioSource == null) return false;
      debugPrint('Streaming from: $audioSource');
    }

    // Reset position when changing surah
    if (mounted) {
      setState(() {
        _currentPosition = Duration.zero;
      });
    }

    try {
      // Use the cubit to load audio - this updates the global state
      final success = await _audioCubit.loadSurah(
        audioUrl: audioSource,
        surahNumber: targetSurah,
        surahName: _currentSurahName,
        surahNameArabic: _currentSurahNameArabic,
        reciterName: _selectedReciter?.name ?? 'Unknown Reciter',
        moshafServer: _selectedMoshaf!.server,
        reciterId: _selectedReciter?.id,
        moshafId: _selectedMoshaf!.id,
        isLocalFile: isLocalFile,
      );

      if (!success) return false;

      // ----------------------------------------------------------------
      // Seek to saved position
      // ----------------------------------------------------------------
      // Case A: Resuming from the Resume Journey feature → use the ms
      //          position stored by ResumeJourneyService for precision.
      // Case B: Normal open → fall back to per-surah SharedPreferences.
      // In both cases we wait until the player has loaded enough data
      // before seeking so we avoid playback glitches.
      // ----------------------------------------------------------------
      int? seekTargetMs;

      if (widget.fromResume && targetSurah == widget.surahNumber) {
        // HIGH PRECISION resume: use saved milliseconds
        final savedMs = sl<ResumeJourneyService>().listeningPositionMs;
        log(
          '▶️ Resume mode — saved position: ${savedMs}ms for surah $targetSurah',
        );
        if (savedMs != null && savedMs > 0) {
          seekTargetMs = savedMs;
        }
      } else {
        // NORMAL open: restore the per-surah last position (seconds granularity)
        final positionKey = 'surah_${targetSurah}_position';
        final prefs = await SharedPreferences.getInstance();
        int? savedSeconds;
        try {
          savedSeconds = prefs.getInt(positionKey);
        } catch (_) {
          final stringValue = prefs.getString(positionKey);
          if (stringValue != null) {
            savedSeconds = int.tryParse(stringValue);
            if (savedSeconds != null) {
              await prefs.setInt(positionKey, savedSeconds);
            }
          }
        }
        if (savedSeconds != null && savedSeconds > 0) {
          seekTargetMs = savedSeconds * 1000;
        }
      }

      if (seekTargetMs != null && seekTargetMs > 0) {
        // Wait until the player is in a seekable state (buffering complete)
        // to avoid glitches. Timeout after 8 s to not block indefinitely.
        const maxWait = Duration(seconds: 8);
        final waitStarted = DateTime.now();
        while (true) {
          final state = _audioCubit.player?.processingState;
          if (state == ProcessingState.ready ||
              state == ProcessingState.buffering) {
            break; // ready is ideal; buffering usually allows seeking too
          }
          if (DateTime.now().difference(waitStarted) > maxWait) {
            log('⚠️ Timed out waiting for player ready state before seeking');
            break;
          }
          await Future.delayed(const Duration(milliseconds: 100));
        }
        await _audioCubit.seek(Duration(milliseconds: seekTargetMs));
        log('⏩ Seeked to ${seekTargetMs}ms');
      }

      // Update download status for the new surah
      _checkIfSurahDownloaded();

      return true;
    } catch (e) {
      debugPrint('❌ Failed to load audio: $e');
      if (mounted) {
        // Show error snackbar with retry action
        SnackBarHelper.showSnackBarOnce(
          context,
          'listening_no_connection'.tr(),
          content: Text(
            'listening_no_connection'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: 'listening_retry'.tr(),
            textColor: Colors.white,
            onPressed: () => _loadAudio(),
          ),
        );
      }
      return false;
    }
  }

  // Future<void> _saveProgress() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setInt(
  //     'surah_${_currentSurahNumber}_position',
  //     _audioCubit.player?.position.inSeconds ?? 0,
  //   );
  //   if (_selectedReciter != null) {
  //     await prefs.setInt('last_reciter_id', _selectedReciter!.id);
  //     await prefs.setInt('last_moshaf_id', _selectedMoshaf!.id);
  //     if (_isDefaultReciter) {
  //       await prefs.setInt('default_reciter_id', _selectedReciter!.id);
  //       await prefs.setInt('default_moshaf_id', _selectedMoshaf!.id);
  //     }
  //   }
  // }

  Future<void> _playPause() async {
    if (_selectedMoshaf == null) {
      // No reciter selected, open selection
      _openReciterSelection();
      return;
    }

    try {
      if (_isPlayerPlaying) {
        await _audioCubit.pause();
        // Save position immediately on pause so Resume Journey is always current
        _persistCurrentPosition();
      } else {
        // Check if we need to load audio first
        if (_audioCubit.player?.audioSource == null) {
          final loaded = await _loadAudio();
          if (!loaded) {
            // _loadAudio already showed the error snackbar
            return;
          }
        }
        await _audioCubit.play();
      }
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('❌ Playback error: $e');
      if (mounted) {
        _showErrorSnackbar('listening_playback_error'.tr());
      }
    }
  }

  void _updateSurahMetadata(int surahNumber) {
    log("anannnann");
    if (_surahs.isEmpty) {
      log("empty surahs");
      return;
    }
    try {
      final meta = _surahs[surahNumber - 1];
      log("metaaaa");
      setState(() {
        _currentSurahNumber = surahNumber;
        _currentSurahName = meta.title;
        _currentSurahNameArabic = meta.titleAr;
        _currentRevelationPlace = meta.place;
        _currentTotalAyahs = meta.count;
        // Reset position and duration when switching surahs to prevent stale progress
        _currentPosition = Duration.zero;
        _currentSurahDuration = null;
      });
      log("message");
    } catch (e) {
      debugPrint('Error updating surah metadata: $e');
    }
  }

  /// Sync local state with AudioCubit when surah changes from media controls
  void _syncWithAudioCubit(AudioState audioState) {
    if (!mounted) return;

    // Update local surah metadata from surahs list using the new surah number
    _updateSurahMetadata(audioState.currentSurahNumber);

    // Update duration from player
    setState(() {
      _currentSurahDuration = audioState.duration;
      _currentPosition = audioState.position;
    });

    log(
      'Synced listening session with media controls: Surah ${audioState.currentSurahNumber}',
    );
  }

  Future<void> _previousSurah() async {
    if (_currentSurahNumber <= 1) return;
    await _audioCubit.stop();

    int targetSurah = _currentSurahNumber - 1;
    bool found = false;

    while (targetSurah >= 1) {
      // Check if current moshaf has this surah
      if (_selectedMoshaf != null &&
          _selectedMoshaf!.isSurahAvailable(targetSurah)) {
        found = true;
        break;
      }

      // Check if current reciter has another moshaf with this surah
      if (_selectedReciter != null) {
        final availableMoshafs = _selectedReciter!.getMoshafsWithSurah(
          targetSurah,
        );
        if (availableMoshafs.isNotEmpty) {
          _selectedMoshaf = availableMoshafs.first;
          found = true;
          break;
        }
      }

      // Not available, show snackbar and try previous
      if (mounted) {
        final meta = _surahs[targetSurah - 1];
        _showErrorSnackbar(
          'listening_surah_not_available'.tr(namedArgs: {'surah': meta.title}),
        );
      }
      targetSurah--;
    }

    if (found) {
      _updateSurahMetadata(targetSurah);
      await Future.delayed(Duration.zero);
      await _loadAudio(surahNumber: targetSurah);
      await _audioCubit.play();
    } else {
      if (mounted) {
        _showErrorSnackbar('listening_no_previous_surah'.tr());
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _nextSurah() async {
    if (_currentSurahNumber >= 114) return;
    await _audioCubit.stop();

    int targetSurah = _currentSurahNumber + 1;
    bool found = false;

    while (targetSurah <= 114) {
      // Check if current moshaf has this surah
      if (_selectedMoshaf != null &&
          _selectedMoshaf!.isSurahAvailable(targetSurah)) {
        found = true;
        break;
      }

      // Check if current reciter has another moshaf with this surah
      if (_selectedReciter != null) {
        final availableMoshafs = _selectedReciter!.getMoshafsWithSurah(
          targetSurah,
        );
        if (availableMoshafs.isNotEmpty) {
          _selectedMoshaf = availableMoshafs.first;
          found = true;
          break;
        }
      }

      // Not available, show snackbar and try next
      if (mounted) {
        final meta = _surahs[targetSurah - 1];
        _showErrorSnackbar(
          'listening_surah_not_available'.tr(namedArgs: {'surah': meta.title}),
        );
      }
      targetSurah++;
    }

    if (found) {
      _updateSurahMetadata(targetSurah);
      await Future.delayed(Duration.zero);
      await _loadAudio(surahNumber: targetSurah);
      await _audioCubit.play();
    } else {
      if (mounted) {
        _showErrorSnackbar('listening_no_next_surah'.tr());
      }
    }
    if (mounted) setState(() {});
  }

  void _openSurahSelection() async {
    final selectedSurah = await showSurahSelectionSheet(
      context: context,
      surahs: _surahs,
      currentSurahIndex: _currentSurahNumber,
    );

    if (selectedSurah != null && selectedSurah != _currentSurahNumber) {
      log("Selected surah: $selectedSurah");
      // Keep current reciter, just check if surah is available
      if (_selectedMoshaf != null &&
          _selectedMoshaf!.isSurahAvailable(selectedSurah)) {
        log("Surah available in current moshaf");
        await _audioCubit.stop();

        // Update metadata BEFORE loading audio so names are correct
        _updateSurahMetadata(selectedSurah);

        // Wait a frame for setState to complete
        await Future.delayed(Duration.zero);

        await _loadAudio(surahNumber: selectedSurah);
        await _audioCubit.play();
        if (mounted) setState(() {});
      } else if (_selectedReciter != null) {
        // Check if any other moshaf from this reciter has the surah
        final availableMoshafs = _selectedReciter!.getMoshafsWithSurah(
          selectedSurah,
        );
        if (availableMoshafs.isNotEmpty) {
          _selectedMoshaf = availableMoshafs.first;
          await _audioCubit.stop();

          // Update metadata BEFORE loading audio
          _updateSurahMetadata(selectedSurah);

          // Wait a frame for setState to complete
          await Future.delayed(Duration.zero);

          await _loadAudio(surahNumber: selectedSurah);
          await _audioCubit.play();
          if (mounted) setState(() {});
        } else {
          // Show snackbar that surah is not available for this reciter
          if (mounted) {
            final meta = _surahs[selectedSurah - 1];
            _showErrorSnackbar(
              'listening_surah_not_available_reciter'.tr(
                namedArgs: {'surah': meta.title},
              ),
            );
          }
        }
      } else {
        // No reciter selected, open selection flow
        _updateSurahMetadata(selectedSurah);
        _openReciterSelection();
      }
    }
  }

  void _openReciterSelection() async {
    // Stop current audio before navigating
    await _audioCubit.stop();

    if (!mounted) return;

    // If we already have a selected reciter in this session, go to recitation selection
    if (_selectedReciter != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecitationSelectionPage(
            reciter: _selectedReciter!,
            currentSurahNumber: _currentSurahNumber,
            surahName: _currentSurahName,
            surahNameArabic: _currentSurahNameArabic,
            revelationPlace: _currentRevelationPlace,
            totalAyahs: _currentTotalAyahs,
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      );
      return;
    }

    // TODO: Default reciter feature - commented out for now
    // final prefs = await SharedPreferences.getInstance();
    // final defaultReciterId = prefs.getInt('default_reciter_id');
    // if (defaultReciterId != null) {
    //   final reciter = await _dataSource.getReciterById(defaultReciterId);
    //   if (reciter != null && mounted) {
    //     Navigator.push(
    //       context,
    //       MaterialPageRoute(
    //         builder: (context) => RecitationSelectionPage(
    //           reciter: reciter,
    //           currentSurahNumber: _currentSurahNumber,
    //           surahName: _currentSurahName,
    //           surahNameArabic: _currentSurahNameArabic,
    //           revelationPlace: _currentRevelationPlace,
    //           totalAyahs: _currentTotalAyahs,
    //           isDark: Theme.of(context).brightness == Brightness.dark,
    //         ),
    //       ),
    //     );
    //     return;
    //   }
    // }

    // No selected reciter, go to reciter selection
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => ReciterSelectionPage(
          currentSurahNumber: _currentSurahNumber,
          surahName: _currentSurahName,
          surahNameArabic: _currentSurahNameArabic,
          revelationPlace: _currentRevelationPlace,
          totalAyahs: _currentTotalAyahs,
          isDark: Theme.of(context).brightness == Brightness.dark,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  void _openLyricsView() {
    // Open lyrics view in a modal bottom sheet that takes most of the screen
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (modalContext) => BlocProvider(
        create: (_) => sl<MushafTextCubit>(),
        child: DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) => SurahLyricsView(
            surahNumber: _currentSurahNumber,
            surahName: _currentSurahName,
            surahNameArabic: _currentSurahNameArabic,
            scrollController: scrollController,
          ),
        ),
      ),
    );
  }

  Future<void> _setAsDefaultReciter() async {
    if (_selectedReciter != null && _selectedMoshaf != null) {
      // If already default, do nothing
      if (_isDefaultReciter) return;

      // Trigger animation
      _defaultButtonAnimController.forward(from: 0);

      // Toggle default state
      setState(() {
        _isDefaultReciter = true;
      });

      final prefs = sl<Prefs>();
      await prefs.saveListeningModeDefaultReciter(_selectedReciter!.id);
      // await prefs.setInt('default_moshaf_id', _selectedMoshaf!.id);
      // await _saveProgress();

      if (mounted) {
        _showSuccessSnackbar(
          'listening_set_default'.tr(
            namedArgs: {
              'reciter': _selectedReciter!.getLocalizedName(
                Localizations.localeOf(context).languageCode,
              ),
            },
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    _audioCubitSubscription?.cancel();
    _downloadService.singleState.removeListener(_onSingleStateChanged);

    // _saveProgress();
    // Don't dispose the player - it's global and should keep playing
    _surahNoAnimationController.dispose();
    _defaultButtonAnimController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  String _formatTime(Duration d) {
    final isArabic = context.locale.languageCode == 'ar';
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    final time = "$m:$s";
    return isArabic ? _toArabicNumerals(time) : time;
  }

  /// Convert English numerals to Arabic numerals
  String _toArabicNumerals(String input) {
    const englishToArabic = {
      '0': '٠',
      '1': '١',
      '2': '٢',
      '3': '٣',
      '4': '٤',
      '5': '٥',
      '6': '٦',
      '7': '٧',
      '8': '٨',
      '9': '٩',
    };
    return input.split('').map((c) => englishToArabic[c] ?? c).join();
  }

  /// Get localized revelation place
  String _getLocalizedRevelationPlace(String place, bool isArabic) {
    if (!isArabic) return place;
    switch (place.toLowerCase()) {
      case 'meccan':
      case 'makkah':
      case 'mecca':
        return 'مكية';
      case 'medinan':
      case 'madinah':
      case 'medina':
        return 'مدنية';
      default:
        return place;
    }
  }

  void _saveListeningProgress() {
    try {
      final playerPositionMs =
          _audioCubit.player?.position.inMilliseconds ??
          _currentPosition.inMilliseconds;
      log(
        '💾 Saving position ${playerPositionMs}ms for surah $_currentSurahNumber',
      );

      sl<ResumeJourneyService>().saveListeningProgress(
        surah: _currentSurahNumber,
        ayah: 1, // precise ayah tracking not available in this mode
        positionMs: playerPositionMs,
        reciterId: _selectedReciter?.id,
        moshafId: _selectedMoshaf?.id,
      );
    } catch (e) {
      log('⚠️ Failed to save listening progress: $e');
    }

    _reportListeningActivity();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    // First check local selected reciter, then fall back to cubit's stored reciter name
    final audioCubitState = _audioCubit.state;
    String reciterName;
    if (_selectedReciter != null) {
      reciterName = _selectedReciter!.getLocalizedName(
        context.locale.languageCode,
      );
    } else if (audioCubitState.reciterName.isNotEmpty) {
      reciterName = audioCubitState.reciterName;
    } else {
      reciterName = isArabic ? "اختر القارئ" : "Select Reciter";
    }

    return WillPopScope(
      onWillPop: () async {
        _saveListeningProgress();
        return true; // يسمح بالخروج
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Stack(
          children: [
            const Positioned.fill(child: AnimatedBackground()),
            SafeArea(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF059669),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        if (isLandscape) {
                          return _buildLandscapeLayout(
                            isDark,
                            isArabic,
                            reciterName,
                          );
                        }
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Column(
                              children: [
                                // Top Bar
                                _buildTopBar(isDark, isArabic),
                                const Gap(20),
                                // Main Player Card
                                _buildPlayerCard(isDark, isArabic, reciterName),
                                const Gap(24),
                                // Metadata Chips
                                _buildMetadataChips(isDark),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(bool isDark, bool isArabic, String reciterName) {
    return Column(
      children: [
        _buildTopBar(isDark, isArabic),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Side: Info Card (Avatar, Names, Badge)
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Reciter Avatar
                          GestureDetector(
                            onTap: _openReciterSelection,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 100, // Smaller in landscape
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(
                                      0xFF059669,
                                    ).withValues(alpha: 0.2),
                                    border: Border.all(
                                      color: const Color(
                                        0xFF059669,
                                      ).withValues(alpha: 0.3),
                                      width: 3,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _selectedReciter?.getLocalizedLetter(
                                            context.locale.languageCode,
                                          ) ??
                                          "?",
                                      style: const TextStyle(
                                        fontFamily: 'Amiri',
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF059669),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black.withValues(alpha: 0.3),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Surah Info Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isDark ? Colors.white24 : Colors.black12,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey.withValues(alpha: 0.05),
                            ),
                            child: AnimatedBuilder(
                              animation: _surahNoSlideAnimation,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(
                                    _surahNoSlideAnimation.value,
                                    0,
                                  ),
                                  child: Text(
                                    "${isArabic ? 'سورة' : 'SURAH'} $_currentSurahNumber",
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF059669),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Primary surah name
                          Text(
                            isArabic
                                ? _currentSurahNameArabic
                                : _currentSurahName,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: isArabic ? 'Amiri' : null,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Secondary surah name
                          Text(
                            isArabic
                                ? _currentSurahName
                                : _currentSurahNameArabic,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: isArabic ? null : 'Amiri',
                              fontSize: 14,
                              color: const Color(0xFF059669),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Reciter Name
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.blueGrey[200]
                                          : Colors.blueGrey[600],
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            "${isArabic ? 'بصوت' : 'Recited by'} ",
                                        style: const TextStyle(
                                          fontFamily: "IBM Plex Sans Arabic",
                                        ),
                                      ),
                                      TextSpan(
                                        text: reciterName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'IBM Plex Sans Arabic',
                                          fontSize: 14,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: _openReciterSelection,
                                child: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          if (_selectedMoshaf != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _selectedMoshaf!.getLocalizedName(
                                context.locale.languageCode,
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(16),
                // Right Side: Controls (Progress, Slider, Controls, Metadata)
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Default Button
                          GestureDetector(
                            onTap: _setAsDefaultReciter,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _isDefaultReciter
                                    ? const Color(0xFF059669)
                                    : const Color(
                                        0xFF059669,
                                      ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(
                                    0xFF059669,
                                  ).withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isDefaultReciter
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 14,
                                    color: _isDefaultReciter
                                        ? Colors.white
                                        : const Color(0xFF059669),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _isDefaultReciter
                                        ? (isArabic ? 'الافتراضي' : 'Default')
                                        : (isArabic
                                              ? 'حفظ كافتراضي'
                                              : 'Set as Default'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _isDefaultReciter
                                          ? Colors.white
                                          : const Color(0xFF059669),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Progress
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatTime(_currentPosition),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _formatTime(
                                  _currentSurahDuration ?? Duration.zero,
                                ),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 6,
                              ),
                              activeTrackColor: const Color(0xFF059669),
                              inactiveTrackColor: isDark
                                  ? Colors.white10
                                  : Colors.black12,
                              thumbColor: const Color(0xFF059669),
                              overlayColor: const Color(
                                0xFF059669,
                              ).withValues(alpha: 0.2),
                            ),
                            child: Slider(
                              value: _currentPosition.inSeconds
                                  .toDouble()
                                  .clamp(
                                    0,
                                    (_currentSurahDuration?.inSeconds ?? 1)
                                        .toDouble(),
                                  ),
                              min: 0,
                              max: (_currentSurahDuration?.inSeconds ?? 1)
                                  .toDouble(),
                              onChanged: (v) {
                                // Update local state immediately for smooth UI
                                setState(() {
                                  _currentPosition = Duration(
                                    seconds: v.toInt(),
                                  );
                                });
                              },
                              onChangeEnd: (v) {
                                // Actually seek when user releases slider
                                _audioCubit.seek(Duration(seconds: v.toInt()));
                              },
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Controls
                          _buildControls(isDark),

                          const SizedBox(height: 24),
                          // Metadata (Revelation place etc)
                          Row(
                            children: [
                              _metaChip(
                                Icons.place_outlined,
                                isArabic ? "النوع" : "Type",
                                _getLocalizedRevelationPlace(
                                  _currentRevelationPlace,
                                  isArabic,
                                ),
                                isDark,
                              ),
                              const SizedBox(width: 12),
                              _metaChip(
                                Icons.format_list_numbered_rounded,
                                isArabic ? "الآيات" : "Ayahs",
                                isArabic
                                    ? _toArabicNumerals('$_currentTotalAyahs')
                                    : '$_currentTotalAyahs',
                                isDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar(bool isDark, bool isArabic) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
            ),
            onPressed: () => Navigator.maybePop(context),
          ),
          Column(
            children: [
              Text(
                isArabic ? "وضع الاستماع" : "Listen",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                isArabic ? "استمع للسورة كاملة" : "Complete Surah",
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Download button
              if (_isDownloading)
                GestureDetector(
                  onTap: () {
                    _downloadService.cancelDownload(
                      surahNumber: _currentSurahNumber,
                      reciterId: _selectedReciter!.id,
                      moshafId: _selectedMoshaf!.id,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: _downloadProgress,
                            strokeWidth: 2.5,
                            backgroundColor: isDark
                                ? Colors.white24
                                : Colors.black12,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            '${(_downloadProgress * 100).toInt()}',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          // Overlay 'X' when pressed? No, just tap to cancel.
                        ],
                      ),
                    ),
                  ),
                )
              else if (_isCurrentSurahDownloaded)
                IconButton(
                  padding: const EdgeInsets.all(12.0),
                  tooltip: isArabic ? 'حذف' : 'Delete',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade400,
                    size: 24,
                  ),
                  onPressed: () async {
                    await _downloadService.deleteSurah(
                      surahNumber: _currentSurahNumber,
                      reciterId: _selectedReciter!.id,
                      moshafId: _selectedMoshaf!.id,
                    );
                    _checkIfSurahDownloaded();
                  },
                )
              else
                IconButton(
                  icon: Icon(
                    Icons.download_rounded,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  tooltip: isArabic ? 'خيارات التحميل' : 'Download options',
                  onPressed: _startCurrentSurahDownload,
                ),
              // Share / Copy audio button
              if (_selectedReciter != null && _selectedMoshaf != null)
                IconButton(
                  icon: Icon(
                    Icons.share_rounded,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  tooltip: isArabic ? 'مشاركة الصوت' : 'Share audio',
                  onPressed: () => _showShareAudioSheet(isDark, isArabic),
                ),
              // Lyrics button
              IconButton(
                icon: Icon(
                  Icons.lyrics_rounded,
                  color: isDark ? Colors.white : Colors.black,
                ),
                tooltip: isArabic ? 'نص السورة' : 'Surah Text',
                onPressed: _openLyricsView,
              ),
              // Playlist button
              IconButton(
                icon: Icon(
                  Icons.playlist_play_rounded,
                  color: isDark ? Colors.white : Colors.black,
                ),
                tooltip: isArabic ? 'قائمة السور' : 'Surah List',
                onPressed: _openSurahSelection,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showShareAudioSheet(bool isDark, bool isArabic) {
    final reciter = _selectedReciter;
    final moshaf = _selectedMoshaf;
    if (reciter == null || moshaf == null) return;
    final url = moshaf.getSurahAudioUrl(_currentSurahNumber);
    if (url == null || url.isEmpty) return;
    final surahTitle = _currentSurahName;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(
                    Icons.audio_file_rounded,
                    color: Color(0xFF10B981),
                  ),
                  title: Text(
                    isArabic
                        ? 'مشاركة ملف الصوت (MP3)'
                        : 'Share MP3 Audio File',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    isArabic
                        ? 'للاستخدام في المونتاج ومشاركة المقاطع'
                        : 'Ready for video editors and sharing',
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _shareCurrentSurahAudioFile(
                      reciter: reciter,
                      moshaf: moshaf,
                      surahTitle: surahTitle,
                      isArabic: isArabic,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.link_rounded,
                    color: Color(0xFF0EA5E9),
                  ),
                  title: Text(
                    isArabic ? 'نسخ رابط الصوت المباشر' : 'Copy Direct Audio Link',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await Clipboard.setData(ClipboardData(text: url));
                    if (!mounted) return;
                    SnackBarHelper.showSnackBarOnce(
                      context,
                      'audio_link_copied',
                      content: Text(
                        isArabic
                            ? 'تم نسخ رابط التلاوة'
                            : 'Audio link copied to clipboard',
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _shareCurrentSurahAudioFile({
    required Reciter reciter,
    required Moshaf moshaf,
    required String surahTitle,
    required bool isArabic,
  }) async {
    String? path = await _downloadService.getDownloadedSurahPath(
      surahNumber: _currentSurahNumber,
      reciterId: reciter.id,
      moshafId: moshaf.id,
    );
    if (path == null) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'preparing_audio_share',
          content: Text(
            isArabic
                ? 'جاري تجهيز ملف الصوت للمشاركة...'
                : 'Preparing MP3 audio file for sharing...',
          ),
        );
      }
      final audioUrl = moshaf.getSurahAudioUrl(_currentSurahNumber);
      if (audioUrl == null || audioUrl.isEmpty) return;
      path = await _downloadService.downloadSurah(
        audioUrl: audioUrl,
        surahNumber: _currentSurahNumber,
        reciterId: reciter.id,
        reciterName: reciter.name,
        moshafId: moshaf.id,
        surahName: surahTitle,
      );
      _checkIfSurahDownloaded();
    }

    if (path == null) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'audio_share_failed',
          content: Text(
            isArabic
                ? 'تعذّر تجهيز ملف الصوت للمشاركة'
                : 'Could not download audio file to share',
          ),
        );
      }
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: 'audio/mpeg')],
        text: '$surahTitle - ${reciter.name}',
      ),
    );
  }

  Widget _buildPlayerCard(bool isDark, bool isArabic, String reciterName) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0F172A).withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Reciter Avatar
          GestureDetector(
            onTap: _openReciterSelection,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF059669).withValues(alpha: 0.2),
                    border: Border.all(
                      color: const Color(0xFF059669).withValues(alpha: 0.3),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF059669).withValues(alpha: 0.2),
                        blurRadius: 40,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _selectedReciter?.getLocalizedLetter(
                            context.locale.languageCode,
                          ) ??
                          "?",
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                  child: const Icon(Icons.edit, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Surah Info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? Colors.white24 : Colors.black12,
              ),
              borderRadius: BorderRadius.circular(20),
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.withValues(alpha: 0.05),
            ),
            child: AnimatedBuilder(
              animation: _surahNoSlideAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_surahNoSlideAnimation.value, 0),
                  child: Text(
                    "${isArabic ? 'سورة' : 'SURAH'} $_currentSurahNumber",
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Primary surah name (Arabic when ar, English when en)
          Text(
            isArabic ? _currentSurahNameArabic : _currentSurahName,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'Amiri' : null,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          // Secondary surah name (English when ar, Arabic when en)
          Text(
            isArabic ? _currentSurahName : _currentSurahNameArabic,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: isArabic ? null : 'Amiri',
              fontSize: 18,
              color: const Color(0xFF059669),
            ),
          ),
          const SizedBox(height: 8),

          // Reciter Name
          GestureDetector(
            onTap: _openReciterSelection,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: RichText(
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark
                            ? Colors.blueGrey[200]
                            : Colors.blueGrey[600],
                      ),
                      children: [
                        TextSpan(
                          text: "${isArabic ? 'بصوت' : 'Recited by'} ",
                          style: const TextStyle(
                            fontFamily: "IBM Plex Sans Arabic",
                          ),
                        ),
                        TextSpan(
                          text: reciterName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'IBM Plex Sans Arabic',
                            fontSize: 17,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          // Recitation (Moshaf) Name
          if (_selectedMoshaf != null) ...[
            const SizedBox(height: 4),
            Text(
              _selectedMoshaf!.getLocalizedName(context.locale.languageCode),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
          const SizedBox(height: 8),

          // Set as Default Button
          GestureDetector(
            onTap: _setAsDefaultReciter,
            child: AnimatedBuilder(
              animation: _defaultButtonScaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _defaultButtonScaleAnimation.value,
                  child: child,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _isDefaultReciter
                      ? const Color(0xFF059669)
                      : const Color(0xFF059669).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF059669).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: Icon(
                        _isDefaultReciter
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        key: ValueKey(_isDefaultReciter),
                        size: 14,
                        color: _isDefaultReciter
                            ? Colors.white
                            : const Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isDefaultReciter
                          ? (isArabic ? 'الافتراضي' : 'Default')
                          : (isArabic ? 'حفظ كافتراضي' : 'Set as Default'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _isDefaultReciter
                            ? Colors.white
                            : const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatTime(_currentPosition),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(
                _formatTime(_currentSurahDuration ?? Duration.zero),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              activeTrackColor: const Color(0xFF059669),
              inactiveTrackColor: isDark ? Colors.white10 : Colors.black12,
              thumbColor: const Color(0xFF059669),
              overlayColor: const Color(0xFF059669).withValues(alpha: 0.2),
            ),
            child: Slider(
              value: _currentPosition.inSeconds.toDouble().clamp(
                0,
                (_currentSurahDuration?.inSeconds ?? 1).toDouble(),
              ),
              min: 0,
              max: (_currentSurahDuration?.inSeconds ?? 1).toDouble(),
              onChanged: (v) {
                // Update local state immediately for smooth UI
                setState(() {
                  _currentPosition = Duration(seconds: v.toInt());
                });
              },
              onChangeEnd: (v) {
                // Actually seek when user releases slider
                _audioCubit.seek(Duration(seconds: v.toInt()));
              },
            ),
          ),
          const SizedBox(height: 24),

          // Controls
          _buildControls(isDark),
        ],
      ),
    );
  }

  Widget _buildControls(bool isDark) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Previous Surah
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              Icons.skip_previous_rounded,
              size: 28,
              color: isDark ? Colors.white : Colors.black87,
            ),
            onPressed: _previousSurah,
          ),
          const Gap(24),

          // Rewind 5s
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.replay_5_rounded,
                  size: 22,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
                const Text("-5s", style: TextStyle(fontSize: 9)),
              ],
            ),
            onPressed: () => _audioCubit.seekBackward(5),
          ),
          const Gap(24),

          // Play/Pause
          GestureDetector(
            onTap: _playPause,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF059669),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF059669).withValues(alpha: 0.4),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: Icon(
                _isPlayerPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const Gap(24),

          // Forward 5s
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.forward_5_rounded,
                  size: 22,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
                const Text("+5s", style: TextStyle(fontSize: 9)),
              ],
            ),
            onPressed: () => _audioCubit.seekForward(5),
          ),
          const Gap(24),

          // Next Surah
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              Icons.skip_next_rounded,
              size: 28,
              color: isDark ? Colors.white : Colors.black87,
            ),
            onPressed: _nextSurah,
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataChips(bool isDark) {
    final isArabic = context.locale.languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Row(
        children: [
          _metaChip(
            Icons.access_time_rounded,
            isArabic ? "المدة" : "Duration",
            _formatTime(_currentSurahDuration ?? Duration.zero),
            isDark,
          ),
          const SizedBox(width: 12),
          _metaChip(
            Icons.place_outlined,
            isArabic ? "النوع" : "Type",
            _getLocalizedRevelationPlace(_currentRevelationPlace, isArabic),
            isDark,
          ),
          const SizedBox(width: 12),
          _metaChip(
            Icons.format_list_numbered_rounded,
            isArabic ? "الآيات" : "Ayahs",
            isArabic
                ? _toArabicNumerals("$_currentTotalAyahs")
                : "$_currentTotalAyahs",
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label, String value, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0F172A).withValues(alpha: 0.5)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF059669)),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.grey,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
