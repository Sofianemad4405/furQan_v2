part of 'listening_session.dart';

extension _ListeningControls on _ListeningSessionScreenState {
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
        create: (context) => context.read<MushafTextCubit Function()>()(),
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
          const Gap(FurqanSpace.xl),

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
          const Gap(FurqanSpace.xl),

          // Play/Pause
          GestureDetector(
            onTap: _playPause,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: FurqanColors.emerald,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: FurqanColors.emerald.withValues(alpha: 0.4),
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
          const Gap(FurqanSpace.xl),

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
          const Gap(FurqanSpace.xl),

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
