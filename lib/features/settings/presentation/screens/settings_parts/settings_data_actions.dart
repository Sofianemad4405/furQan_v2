part of '../settings.dart';

extension _SettingsDataActions on _SettingsScreenState {
  Future<void> _loadPersistentPrayerSettings() async {
    final enabled = await PrayerNotificationService().isEnabled();
    if (mounted) {
      _updateState(() {
        _isPersistentPrayerEnabled = enabled;
      });
    }
  }

  Future<void> _togglePersistentPrayer(bool value) async {
    _updateState(() {
      _isPersistentPrayerEnabled = value;
    });
    await PrayerNotificationService().setEnabled(value);
  }

  Future<void> _loadFajrAlarmSettings() async {
    final service = NotificationService();
    final enabled = await service.isFajrAlarmEnabled();
    final offset = await service.getFajrAlarmOffsetMinutes();
    _updateState(() {
      _isFajrAlarmEnabled = enabled;
      _fajrAlarmOffsetMinutes = offset;
    });
  }

  Future<void> _updateFajrAlarm({bool? enabled, int? offsetMinutes}) async {
    final nextEnabled = enabled ?? _isFajrAlarmEnabled;
    final nextOffset = offsetMinutes ?? _fajrAlarmOffsetMinutes;
    _updateState(() {
      _isFajrAlarmEnabled = nextEnabled;
      _fajrAlarmOffsetMinutes = nextOffset;
    });
    await NotificationService().setFajrAlarmSettings(
      enabled: nextEnabled,
      offsetMinutes: nextOffset,
    );
  }


  Future<void> _getUserData() async {
    final prefs = sl<Prefs>();
    final nameEn = prefs.nameEn;
    final nameAr = prefs.nameAr;
    final photo = prefs.photo;
    final email = prefs.email;
    final bio = prefs.bio;

    // Determine which name to use based on locale
    final locale = Intl.getCurrentLocale();
    final isArabic = locale.startsWith('ar');

    // Use Arabic name if in Arabic locale and it exists, otherwise use English name
    String? displayName;
    if (isArabic && nameAr != null && nameAr.isNotEmpty) {
      displayName = nameAr;
    } else if (nameEn != null && nameEn.isNotEmpty) {
      displayName = nameEn;
    } else if (nameAr != null && nameAr.isNotEmpty) {
      displayName = nameAr;
    } else {
      displayName = prefs.name; // Fallback to old name if exists
    }

    if (mounted) {
      _updateState(() {
        userName = displayName;
        userPhoto = photo;
        userEmail = email;
        userBio = bio;
      });
    }
  }

  Future<void> _refreshData() async {
    await _getUserData();
    await _loadBookmarkedAyahs();
    await _loadDownloadedVerses();
    if (mounted) {
      context.read<SettingsCubit>().loadSettings();
    }
  }

  /// Renders the prayer widget image and pins it to the home screen.
  Future<void> _pinPrayerWidget(BuildContext context, bool isDark) async {
    try {
      // First render the latest widget image
      await HomeWidgetService.updateHomeScreenWidget();

      // Check if pin-to-home is supported and handle single instance
      final success = await HomeWidgetService.requestPinWidget();
      if (!success) {
        // Fallback: tell the user to add manually if not supported
        if (context.mounted) {
          SnackBarHelper.showSnackBarOnce(
            context,
            'widget_pin_not_supported'.tr(),
            content: Text(
              'widget_pin_not_supported'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.black87,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
        }
      }
    } catch (e) {
      log('❌ Pin widget failed: $e');
      if (context.mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'widget_pin_error'.tr(),
          content: Text(
            'widget_pin_error'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }
    }
  }

  /// Renders the azkar widget image and pins it to the home screen.
  // ignore: unused_element
  Future<void> _pinAzkarWidget(BuildContext context, bool isDark) async {
    try {
      // First render the latest widget image
      // await AzkarWidgetService.updateWidget();

      // Check if pin-to-home is supported (Android 8.0+)
      final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
      if (supported) {
        await HomeWidget.requestPinWidget(
          name: 'AzkarWidgetProvider',
          qualifiedAndroidName: 'com.sofiiiaaan.furqan.AzkarWidgetProvider',
        );
      } else {
        // Fallback: tell the user to add manually
        if (context.mounted) {
          SnackBarHelper.showSnackBarOnce(
            context,
            'widget_pin_not_supported'.tr(),
            content: Text(
              'widget_pin_not_supported'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.black87,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
        }
      }
    } catch (e) {
      log('❌ Pin azkar widget failed: $e');
      if (context.mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'widget_pin_error'.tr(),
          content: Text(
            'widget_pin_error'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }
    }
  }

  Future<void> _loadBookmarkedAyahs() async {
    final revision = ++_bookmarkRevision;
    bool superseded() => !mounted || revision != _bookmarkRevision;

    _updateState(() {
      _isLoadingBookmarks = true;
    });

    try {
      final likedAyahsDataSource = sl<LikedAyahsDataSource>();
      final readingLocalDataSource = sl<ReadingLocalDataSource>();

      // Get the bookmarked ayahs map: {"1": [1, 5, 10], "2": [3, 7]}
      final likedMap = await likedAyahsDataSource.getLikedAyahs();

      if (superseded()) return;
      final entries = likedMap.entries.where((entry) => entry.value.isNotEmpty);
      final allMeta = entries.isEmpty
          ? const <SurahMetaModel>[]
          : await readingLocalDataSource.getAllSurahMeta();
      final List<LikedAyahDisplay> displayList = [];

      // For each surah with bookmarked ayahs
      for (final entry in entries) {
        final surahIndex = entry.key;
        final verseNumbers = entry.value;

        try {
          if (superseded()) return;
          final surahMeta = allMeta.firstWhere(
            (m) => int.parse(m.index) == int.parse(surahIndex),
          );
          final surah = await readingLocalDataSource.getSurah(surahIndex);
          if (superseded()) return;

          // For each bookmarked verse in this surah
          for (final verseNumber in verseNumbers) {
            final verse = surah.verses
                .where((v) => v.verseNumber == verseNumber)
                .firstOrNull;
            if (verse == null) continue;

            displayList.add(
              LikedAyahDisplay(
                surahIndex: surahIndex,
                surahName: surahMeta.titleEn,
                surahNameAr: surahMeta.titleAr,
                verseNumber: verseNumber,
                text: verse.text,
                translation: verse.translation,
              ),
            );
          }
        } catch (e) {
          log('Error loading surah $surahIndex: $e');
        }
      }

      // Sort by surah index, then by verse number
      displayList.sort((a, b) {
        final surahCompare = int.parse(
          a.surahIndex,
        ).compareTo(int.parse(b.surahIndex));
        if (surahCompare != 0) return surahCompare;
        return a.verseNumber.compareTo(b.verseNumber);
      });

      if (superseded()) return;
      _updateState(() {
        _bookmarkedAyahs = displayList;
        _isLoadingBookmarks = false;
      });
    } catch (e) {
      if (superseded()) return;
      log('Error loading bookmarked ayahs: $e');
      _updateState(() {
        _isLoadingBookmarks = false;
      });
    }
  }

  Future<void> _loadDownloadedVerses() async {
    if (_isLoadingDownloaded) return;

    _updateState(() {
      _isLoadingDownloaded = true;
    });

    try {
      // Load downloaded surahs
      await _loadDownloadedSurahs();

      final cacheDataSource = sl<ReadingCacheDataSource>();
      final readingLocalDataSource = sl<ReadingLocalDataSource>();

      final cachedVerses = await cacheDataSource.listCachedVerses();
      final List<LikedAyahDisplay> displayList = [];

      for (final item in cachedVerses) {
        try {
          final surah = await readingLocalDataSource.getSurah(item.surahIndex);
          final verse = surah.verses.firstWhere(
            (v) => v.verseNumber == item.verseNumber,
            orElse: () => surah.verses.first,
          );

          final allMeta = await readingLocalDataSource.getAllSurahMeta();
          final surahMeta = allMeta.firstWhere(
            (m) => int.parse(m.index) == int.parse(item.surahIndex),
            orElse: () => allMeta.first,
          );

          displayList.add(
            LikedAyahDisplay(
              surahIndex: item.surahIndex,
              surahName: surahMeta.titleEn,
              surahNameAr: surahMeta.titleAr,
              verseNumber: item.verseNumber,
              text: verse.text,
              translation: verse.translation,
              reciterId: item.reciterId,
            ),
          );
        } catch (e) {
          log('Error loading cached verse: $e');
        }
      }

      // Sort by surah index, then by verse number
      displayList.sort((a, b) {
        final surahCompare = int.parse(
          a.surahIndex,
        ).compareTo(int.parse(b.surahIndex));
        if (surahCompare != 0) return surahCompare;
        return a.verseNumber.compareTo(b.verseNumber);
      });

      _updateState(() {
        _downloadedVerses = displayList;
        _isLoadingDownloaded = false;
      });
    } catch (e) {
      log('Error listing cached verses: $e');
      _updateState(() {
        _isLoadingDownloaded = false;
      });
    }
  }

  Future<void> _loadDownloadedSurahs() async {
    try {
      final surahs = await _surahDownloadService.getDownloadedSurahs();
      if (mounted) {
        _updateState(() {
          _downloadedSurahs = surahs;
        });
      }
    } catch (e) {
      log('Error loading downloaded surahs: $e');
    }
  }

  Future<void> _deleteDownloadedSurah(DownloadedSurah surah) async {
    // Stop audio if this surah is currently playing
    final audioCubit = context.read<AudioCubit>();
    if (audioCubit.state.currentSurahNumber == surah.surahNumber &&
        audioCubit.state.audioType == AudioType.quran) {
      audioCubit.stop();
    }

    final success = await _surahDownloadService.deleteSurah(
      surahNumber: surah.surahNumber,
      reciterId: surah.reciterId,
      moshafId: surah.moshafId,
    );

    if (success && mounted) {
      _updateState(() {
        _downloadedSurahs.removeWhere(
          (s) =>
              s.surahNumber == surah.surahNumber &&
              s.reciterId == surah.reciterId &&
              s.moshafId == surah.moshafId,
        );
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      SnackBarHelper.showSnackBarOnce(
        context,
        context.locale.languageCode == 'ar'
            ? 'تم حذف السورة المحملة'
            : 'Downloaded surah deleted',
        content: Text(
          context.locale.languageCode == 'ar'
              ? 'تم حذف السورة المحملة'
              : 'Downloaded surah deleted',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
    }
  }

  /// Deletes all surahs in a group (moshaf or reciter level) without per-item snackbars.
  Future<void> _deleteGroupSurahs(List<DownloadedSurah> surahs) async {
    final audioCubit = context.read<AudioCubit>();
    for (final s in surahs) {
      if (audioCubit.state.currentSurahNumber == s.surahNumber &&
          audioCubit.state.audioType == AudioType.quran) {
        audioCubit.stop();
      }
      await _surahDownloadService.deleteSurah(
        surahNumber: s.surahNumber,
        reciterId: s.reciterId,
        moshafId: s.moshafId,
      );
    }
    if (mounted) {
      final isArabic = context.locale.languageCode == 'ar';
      _updateState(() {
        for (final s in surahs) {
          _downloadedSurahs.removeWhere(
            (d) =>
                d.surahNumber == s.surahNumber &&
                d.reciterId == s.reciterId &&
                d.moshafId == s.moshafId,
          );
        }
      });
      SnackBarHelper.showSnackBarOnce(
        context,
        isArabic
            ? 'تم حذف ${surahs.length} سورة'
            : '${surahs.length} surahs deleted',
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
    }
  }

  Future<void> _unbookmarkAyah(LikedAyahDisplay ayah) async {
    try {
      final likedAyahsDataSource = sl<LikedAyahsDataSource>();
      await likedAyahsDataSource.toggleAyahLike(
        surahIndex: ayah.surahIndex,
        verseNumber: ayah.verseNumber,
      );

      // Find the index of the ayah to remove
      final index = _bookmarkedAyahs.indexWhere(
        (a) =>
            a.surahIndex == ayah.surahIndex &&
            a.verseNumber == ayah.verseNumber,
      );

      if (index != -1) {
        // Remove with animation
        final removedAyah = _bookmarkedAyahs[index];
        _updateState(() {
          _bookmarkedAyahs.removeAt(index);
        });

        _bookmarkedAyahsListKey.currentState?.removeItem(index, (
          context,
          animation,
        ) {
          return _buildAnimatedAyahCard(removedAyah, animation);
        }, duration: const Duration(milliseconds: 400));
      }

      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'settings_ayah_unbookmarked'.tr(),
          content: Text(
            'settings_ayah_unbookmarked'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF6366F1),
        );
      }
    } catch (e) {
      log('Error unbookmarking ayah: $e');
    }
  }

  Future<void> _removeDownloadedVerse(LikedAyahDisplay ayah) async {
    try {
      await sl<ReadingRepository>().removeVerseAudio(
        ayah.surahIndex,
        ayah.verseNumber,
        reciterId: ayah.reciterId,
      );

      _updateState(() {
        _downloadedVerses.removeWhere(
          (v) =>
              v.surahIndex == ayah.surahIndex &&
              v.verseNumber == ayah.verseNumber &&
              v.reciterId == ayah.reciterId,
        );
      });

      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'settings_ayah_removed_download'.tr(),
          content: Text('settings_ayah_removed_download'.tr()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10B981),
        );
      }
    } catch (e) {
      log('Error removing downloaded verse: $e');
    }
  }

  Future<void> _removeAllDownloadedSurahs() async {
    if (_downloadedSurahs.isEmpty) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        title: Text(
          isArabic
              ? 'حذف جميع السور المحملة؟'
              : 'Remove all downloaded surahs?',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          ),
        ),
        content: Text(
          isArabic
              ? 'سيتم حذف ${_downloadedSurahs.length} سورة محملة. لا يمكن التراجع عن هذا الإجراء.'
              : 'This will remove ${_downloadedSurahs.length} downloaded surahs. This action cannot be undone.',
          style: TextStyle(
            color: isDark ? Colors.blueGrey[200] : Colors.black87,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'common_cancel'.tr(),
              style: TextStyle(
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isArabic ? 'حذف الكل' : 'Remove All',
              style: TextStyle(
                color: Colors.red,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _surahDownloadService.deleteAllDownloads();

      _updateState(() {
        _downloadedSurahs.clear();
      });

      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          isArabic
              ? 'تم حذف جميع السور المحملة'
              : 'All downloaded surahs removed',
          content: Text(
            isArabic
                ? 'تم حذف جميع السور المحملة'
                : 'All downloaded surahs removed',
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10B981),
        );
      }
    } catch (e) {
      log('Error removing all downloaded surahs: $e');
    }
  }

  Future<void> _removeAllBookmarkedAyahs() async {
    if (_bookmarkedAyahs.isEmpty) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        title: Text(
          'settings_remove_all_bookmarks_title'.tr(),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontFamily: context.locale.languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : null,
          ),
        ),
        content: Text(
          'settings_remove_all_bookmarks_message'.tr(),
          style: TextStyle(
            color: isDark ? Colors.blueGrey[200] : Colors.black87,
            fontFamily: context.locale.languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'common_cancel'.tr(),
              style: TextStyle(
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'settings_remove_all'.tr(),
              style: TextStyle(
                color: Colors.red,
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final likedAyahsDataSource = sl<LikedAyahsDataSource>();
      for (final ayah in List.from(_bookmarkedAyahs)) {
        await likedAyahsDataSource.toggleAyahLike(
          surahIndex: ayah.surahIndex,
          verseNumber: ayah.verseNumber,
        );
      }

      _updateState(() {
        _bookmarkedAyahs.clear();
      });

      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'settings_all_bookmarks_removed'.tr(),
          content: Text('settings_all_bookmarks_removed'.tr()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF6366F1),
        );
      }
    } catch (e) {
      log('Error removing all bookmarked ayahs: $e');
    }
  }


  Future<void> _navigateToProfileEdit(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) async {
    final userState = context.read<UserProgressCubit>().state;
    String? name = userName;
    String? email = userEmail;
    String? bio = userBio;
    String? photo = userPhoto;
    int streak = 0;
    int ayahs = 0;
    int surahs = 0;

    // Use stored values or progress values if available
    if (userState.progress != null) {
      streak = userState.progress!.bestStreak;
      ayahs = userState.progress!.totalAyahsRead;
      surahs = userState.progress!.totalSurahsRead;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: EditProfileView(
            isDark: isDark,
            textColor: textColor,
            subTextColor: subTextColor,
            cardColor: cardColor,
            borderColor: borderColor,
            onCancel: () {},
            onSave: () {},
            userPhoto: photo,
            userName: name,
            userEmail: email,
            userBio: bio,
            streak: streak,
            ayahs: ayahs,
            surahs: surahs,
          ),
        ),
      ),
    );
    // Refresh user data when returning from edit profile
    await _getUserData();
  }

}
