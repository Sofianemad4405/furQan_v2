import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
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
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import '../widgets/listening_player.dart';
import '../widgets/listening_toolbar.dart';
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
  late final _dataSource = context.read<RecitersDataSource>();

  // Current state
  int _loadRevision = 0;
  int _currentSurahNumber = 1;
  String _currentSurahName = '';
  String _currentSurahNameArabic = '';
  String _currentRevelationPlace = '';
  int _currentTotalAyahs = 0;

  // Audio state
  Duration? _currentSurahDuration;

  // Reciter state
  Reciter? _selectedReciter;
  Moshaf? _selectedMoshaf;
  bool _isLoading = false; // Changed to false - no loading state on init
  bool _isDefaultReciter = false;
  List<SurahMeta> _surahs = [];

  // AudioCubit owns listening credit, including background playback.
  Timer? _resumeTimer;
  final _subscriptions = <StreamSubscription<dynamic>>[];

  // Animation for surahNo
  late AnimationController _surahNoAnimationController;
  late Animation<double> _surahNoSlideAnimation;

  // Animation for set as default button
  late AnimationController _defaultButtonAnimController;
  late Animation<double> _defaultButtonScaleAnimation;

  late final prefs = context.read<Prefs>();

  late final ResumeJourneyService _resumeService;

  @override
  void initState() {
    super.initState();
    _resumeService = ResumeJourneyScope.read(context);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _initializeState();
    _initializeAnimation();
    _fetchSurahs();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // If NOT continuing a session (default), stop everything for a fresh start
      if (!widget.shouldContinueSession) {
        await _audioCubit.stop();
        if (!mounted) return;
        await _audioCubit.resetState();
        if (!mounted) return;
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
        setState(() {
          _selectedReciter = widget.initialReciter;
          _selectedMoshaf = widget.initialMoshaf;
        });
        await _loadAudio();
        await _checkIfDefault();
      } else {
        await _loadSavedReciter();
      }
    });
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
              _currentSurahDuration = audioState.duration;
              _isLoading = false;
            });
          }
          await _checkIfDefault();
        }
      }
    } catch (e) {
      log('🔴 Error syncing from AudioCubit: $e');
    }
  }

  /// Fire-and-forget position save — safe to call from sync contexts.
  void _persistCurrentPosition() {
    final posMs =
        _audioCubit.player?.position.inMilliseconds ??
        _audioCubit.state.position.inMilliseconds;
    if (posMs <= 0) return;
    _resumeService.saveListeningProgress(
      surah: _currentSurahNumber,
      ayah: 1,
      positionMs: posMs,
      reciterId: _selectedReciter?.id,
      moshafId: _selectedMoshaf?.id,
    );
  }

  Future<void> _fetchSurahs() async {
    final surahs = await context.read<GetAllSurahMetaUseCase>()();
    if (mounted) setState(() => _surahs = surahs);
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

    Prefs.animationsNotifier.addListener(_syncMotion);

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _syncMotion() {
    if (Prefs.animationsNotifier.value &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!_surahNoAnimationController.isAnimating) {
        _surahNoAnimationController.repeat(reverse: true);
      }
    } else {
      _surahNoAnimationController.value = 0.5;
    }
  }

  void _setupPlayerListeners() {
    final player = _audioCubit.player;
    if (player == null) return;

    _subscriptions.add(
      player.playerStateStream.listen((state) {
        if (!mounted) return;
        if (state.playing && state.processingState == ProcessingState.ready) {
          _resumeTimer ??= Timer.periodic(
            const Duration(seconds: 10),
            (_) => _persistCurrentPosition(),
          );
        } else {
          _resumeTimer?.cancel();
          _resumeTimer = null;
        }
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
      }),
    );

    _subscriptions.add(
      player.playbackEventStream.listen(
        null,
        onError: (Object e, StackTrace st) {
          if (mounted) _showErrorSnackbar('listening_playback_error'.tr());
        },
      ),
    );

    // The slider and timestamps display whole seconds. AudioCubit already
    // subscribes to the player's position and duration streams.
    _subscriptions.add(
      _audioCubit.stream.listen((state) {
        if (!mounted || !state.hasAudio || state.audioType != AudioType.quran) {
          return;
        }
        if (state.currentSurahNumber != 0 &&
            state.currentSurahNumber != _currentSurahNumber) {
          _syncWithAudioCubit(state);
        } else if (state.duration != _currentSurahDuration) {
          setState(() {
            _currentSurahDuration = state.duration;
          });
        }
      }),
    );
  }

  /// Check if current surah is downloaded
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
    final defaultReciterId = prefs.listeningModeDefaultReciter;
    if (mounted && _selectedReciter != null && _selectedMoshaf != null) {
      setState(() {
        _isDefaultReciter = _selectedReciter!.id == defaultReciterId;
      });
    }
  }

  Future<void> _loadSavedReciter() async {
    try {
      // Check for default reciter first
      int? targetReciterId = prefs.listeningModeDefaultReciter;
      int? targetMoshafId;

      if (widget.fromResume) {
        final savedReciterId = _resumeService.listeningReciterId;
        if (savedReciterId != null) {
          targetReciterId = savedReciterId;
          targetMoshafId = _resumeService.listeningMoshafId;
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
    final moshaf = _selectedMoshaf;
    if (!mounted || moshaf == null) return false;
    final number = surahNumber ?? _currentSurahNumber;
    final reciter = _selectedReciter;
    final revision = ++_loadRevision;
    final audio = _audioCubit;
    final offset = _resumeService.listeningStart(
      number,
      fromResume: widget.fromResume && number == widget.surahNumber,
    );
    try {
      final path = reciter == null
          ? null
          : await SurahDownloadService.instance.getDownloadedSurahPath(
              surahNumber: number,
              reciterId: reciter.id,
              moshafId: moshaf.id,
            );
      if (!mounted || revision != _loadRevision) return false;
      final source = path ?? moshaf.getSurahAudioUrl(number);
      if (source == null) return false;
      final success = await audio.loadSurah(
        audioUrl: source,
        surahNumber: number,
        surahName: _currentSurahName,
        surahNameArabic: _currentSurahNameArabic,
        reciterName: reciter?.name ?? 'Unknown Reciter',
        moshafServer: moshaf.server,
        reciterId: reciter?.id,
        moshafId: moshaf.id,
        isLocalFile: path != null,
      );
      // loadSurah completes after setUrl/setFilePath. Never seek a newer track.
      if (!success ||
          !mounted ||
          revision != _loadRevision ||
          audio.state.currentSurahNumber != number ||
          audio.state.audioUrl != source) {
        return false;
      }
      if (offset > Duration.zero) await audio.seek(offset);
      return mounted && revision == _loadRevision;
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
    if (_surahs.isEmpty) {
      return;
    }
    try {
      final meta = _surahs[surahNumber - 1];
      setState(() {
        _currentSurahNumber = surahNumber;
        _currentSurahName = meta.title;
        _currentSurahNameArabic = meta.titleAr;
        _currentRevelationPlace = meta.place;
        _currentTotalAyahs = meta.count;
        // Reset position and duration when switching surahs to prevent stale progress
        _currentSurahDuration = null;
      });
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
    });

    log(
      'Synced listening session with media controls: Surah ${audioState.currentSurahNumber}',
    );
  }

  Future<void> _previousSurah() => _move(forward: false);
  Future<void> _nextSurah() => _move(forward: true);

  Future<void> _move({required bool forward}) async {
    final next = _selectedReciter?.adjacentSurah(
      _currentSurahNumber,
      forward: forward,
      preferred: _selectedMoshaf,
    );
    if (next == null || next.number > _surahs.length) {
      _showErrorSnackbar(
        (forward ? 'listening_no_next_surah' : 'listening_no_previous_surah')
            .tr(),
      );
      return;
    }
    await _switchTo(next.number, next.moshaf);
  }

  Future<void> _switchTo(int number, Moshaf moshaf) async {
    final revision = ++_loadRevision;
    await _audioCubit.stop();
    if (!mounted || revision != _loadRevision) return;
    _selectedMoshaf = moshaf;
    _updateSurahMetadata(number);
    if (await _loadAudio(surahNumber: number) && mounted) {
      await _audioCubit.play();
    }
  }

  Future<void> _openSurahSelection() async {
    final number = await showSurahSelectionSheet(
      context: context,
      surahs: _surahs,
      currentSurahIndex: _currentSurahNumber,
    );
    if (!mounted ||
        number == null ||
        number == _currentSurahNumber ||
        number < 1 ||
        number > _surahs.length) {
      return;
    }
    final reciter = _selectedReciter;
    if (reciter == null) {
      _updateSurahMetadata(number);
      _openReciterSelection();
      return;
    }
    final recording = reciter.recordingFor(number, preferred: _selectedMoshaf);
    if (recording == null) {
      _showErrorSnackbar(
        'listening_surah_not_available_reciter'.tr(
          namedArgs: {'surah': _surahs[number - 1].title},
        ),
      );
      return;
    }
    await _switchTo(number, recording);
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

      await prefs.saveListeningModeDefaultReciter(_selectedReciter!.id);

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
    _resumeTimer?.cancel();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    Prefs.animationsNotifier.removeListener(_syncMotion);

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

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

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && mounted) _persistCurrentPosition();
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
                  : ListeningPlayer(
                      toolbar: ListeningToolbar(
                        key: ValueKey((
                          _currentSurahNumber,
                          _selectedReciter?.id,
                          _selectedMoshaf?.id,
                        )),
                        number: _currentSurahNumber,
                        title: _currentSurahName,
                        reciter: _selectedReciter,
                        moshaf: _selectedMoshaf,
                        openLyrics: _openLyricsView,
                        openSurahs: _openSurahSelection,
                        downloads: SurahDownloadService.instance,
                      ),
                      controls: _buildControls(isDark),
                      reciter: _selectedReciter,
                      moshaf: _selectedMoshaf,
                      reciterName: reciterName,
                      number: _currentSurahNumber,
                      name: _currentSurahName,
                      arabicName: _currentSurahNameArabic,
                      place: _currentRevelationPlace,
                      ayahCount: _currentTotalAyahs,
                      duration: _currentSurahDuration,
                      isDefault: _isDefaultReciter,
                      onSelect: _openReciterSelection,
                      onDefault: _setAsDefaultReciter,
                      slide: _surahNoSlideAnimation,
                      scale: _defaultButtonScaleAnimation,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(bool isDark) {
    final isArabic = context.locale.languageCode == 'ar';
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
                Text(
                  isArabic ? '-٥ ث' : '-5s',
                  textDirection: TextDirection.ltr,
                  semanticsLabel: 'listening_rewind_five'.tr(),
                  style: const TextStyle(fontSize: 9),
                ),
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
                Text(
                  isArabic ? '+٥ ث' : '+5s',
                  textDirection: TextDirection.ltr,
                  semanticsLabel: 'listening_forward_five'.tr(),
                  style: const TextStyle(fontSize: 9),
                ),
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
}
