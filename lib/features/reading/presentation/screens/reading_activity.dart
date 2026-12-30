part of 'reading_session.dart';

extension _ReadingActivity on _ReadingSessionScreenState {
  void _setupAutoPlayListener() {
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleAudioCompleted();
      }
    });
  }

  Future<void> _handleAudioCompleted() async {
    if (!mounted) return;

    final prefs = context.read<Prefs>();
    if (!prefs.autoPlay) return;

    final readingCubit = context.read<ReadingCubit>();
    final currentState = readingCubit.state;
    final surah = currentState.surah;

    if (surah == null) return;

    final currentIndex = currentState.currentVerseIndex;
    final nextIndex = currentIndex + 1;

    // Check if we have more verses
    if (nextIndex < surah.verses.length) {
      // Navigate to next ayah
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      // Play next ayah audio after a short delay
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      final verse = surah.verses[nextIndex];
      final verseAudio = await readingCubit.getVerseAudio(
        surah.index,
        verse.verseNumber,
      );

      if (verseAudio != null && verseAudio.path.isNotEmpty) {
        // Stop all other audio before playing (fire-and-forget)
        GlobalAudioManager().stopAllExcept('reading_session');
        await _player.setAudioSource(
          AudioSource.uri(
            Uri.file(verseAudio.path),
            tag: 'verse_${surah.index}_${verse.verseNumber}',
          ),
        );
        await _player.play();
      }
    }
  }

  Future<void> _loadSurahs() async {
    try {
      final getAllSurahMetaUseCase = context.read<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted) {
        _updateState(() {
          _surahs = surahs;
        });
      }
    } catch (e) {
      // Failed to load surahs - sheet will be disabled
    }
  }

  void _onReadingSecond() {
    final state = context.read<ReadingCubit>().state;
    final index = state.currentVerseIndex;
    if (!_readVerseIndices.contains(index)) _reportActivity(index);
  }

  void _resetSession() {
    _updateState(() {
      _clock.reset();

      _sessionAyahs = 0;
      _surahCompleted = false;
      _hasNavigatedVerses = false;
      _readVerseIndices.clear();
    });
    // Stop and reset audio player
    _player.stop();
  }

  void _reportActivity(int verseIndex) {
    if (!mounted) return;
    final cubit = context.read<ReadingCubit>();
    final surah = cubit.state.surah;
    if (surah == null || verseIndex < 0 || verseIndex >= surah.verses.length) {
      return;
    }

    final userProgressCubit = context.read<UserProgressCubit>();
    final homeCubit = context.read<HomeCubit>();

    // Report verse completion stats (only once per verse)
    if (!_readVerseIndices.contains(verseIndex)) {
      _readVerseIndices.add(verseIndex);
      final verse = surah.verses[verseIndex];

      // Calculate hassanat based on Arabic letters only
      // The RPC will calculate: letters_count * 10
      final lettersCount = countArabicLetters(verse.text);

      _updateState(() => _sessionAyahs++);

      // Report ayah read - RPC will update BOTH tables with hassanat
      userProgressCubit.readAyah(
        surahId: _currentSurahIndex,
        ayahId: verseIndex + 1, // ayah numbers are 1-indexed
        lettersCount: lettersCount,
      );

      // Mark that user has navigated between verses (if they've read more than one)
      if (_readVerseIndices.length > 1) {
        _hasNavigatedVerses = true;
      }

      // Check if user completed the entire surah
      // Requirements:
      // 1. User is on the last verse
      // 2. User has actually navigated through verses (not just opened the last verse)
      // 3. User has read ALL verses in the surah
      final isLastVerse = verseIndex == surah.verses.length - 1;
      final allVersesRead = _readVerseIndices.length >= surah.verses.length;

      if (isLastVerse &&
          _hasNavigatedVerses &&
          allVersesRead &&
          !_surahCompleted) {
        _surahCompleted = true;
        // Report surah completion - updates BOTH tables
        userProgressCubit.finishSurah(surahId: _currentSurahIndex);
      }

      // Refresh home screen and stats data to reflect new progress
      homeCubit.loadHome();
    }
  }
  Widget _timeChip(bool isDark, Responsive responsive, bool isLandscape) {
    return ValueListenableBuilder<int>(
      valueListenable: _clock,
      builder: (context, seconds, _) {
        final m = (seconds ~/ 60).toString().padLeft(2, '0');
        final s = (seconds % 60).toString().padLeft(2, '0');
        return _statChip(
          Icons.timer_outlined,
          _localizeNumber('$m:$s', context),
          'reading_stat_time'.tr(),
          isDark,
          responsive,
          isLandscape: isLandscape,
          useExpanded: !isLandscape,
        );
      },
    );
  }

  String _localizeNumber(String input, BuildContext context) {
    if (context.locale.languageCode != 'ar') return input;
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  /// Get localized surah name from _surahs list
  String _getLocalizedSurahName(String fallbackName) {
    if (_surahs.isEmpty ||
        _currentSurahIndex < 1 ||
        _currentSurahIndex > _surahs.length) {
      return fallbackName;
    }
    final surahMeta = _surahs[_currentSurahIndex - 1];
    final isArabic = context.locale.languageCode == 'ar';
    return isArabic ? surahMeta.titleAr : surahMeta.title;
  }
  Widget _statChip(
    IconData icon,
    String val,
    String label,
    bool isDark,
    Responsive responsive, {
    bool isLandscape = false,
    bool useExpanded = true,
  }) {
    // Fixed smaller values in landscape
    final verticalPadding = isLandscape ? 6.0 : responsive.sp(12);
    final borderRadius = isLandscape ? 10.0 : responsive.radius(16);
    final iconSize = isLandscape ? 14.0 : responsive.iconSize(18);
    final valFontSize = isLandscape ? 10.0 : responsive.fontSize(13);
    final labelFontSize = isLandscape ? 8.0 : responsive.fontSize(10);
    final spacing = isLandscape ? 2.0 : responsive.sp(4);

    final child = Container(
      width: useExpanded ? null : double.infinity,
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: iconSize, color: FurqanColors.emerald),
          SizedBox(height: spacing),
          Flexible(
            child: Text(
              val,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: valFontSize,
                color: isDark ? Colors.white : Colors.black,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: labelFontSize,
                color: isDark ? Colors.white70 : FurqanColors.inkMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (useExpanded) {
      return Expanded(child: child);
    }
    return child;
  }

  Widget _circleBtn(
    IconData icon,
    bool isDark,
    VoidCallback onTap,
    Responsive responsive, {
    bool isLandscape = false,
  }) {
    final padding = isLandscape ? 6.0 : responsive.sp(10);
    final iconSize = isLandscape ? 16.0 : responsive.iconSize(20);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
