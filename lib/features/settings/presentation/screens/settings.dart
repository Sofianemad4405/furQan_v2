import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'package:furqan/features/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';

import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/settings/data/models/liked_ayah_display.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_state.dart';
import 'package:furqan/features/settings/presentation/screens/adhan_voice_selection_screen.dart';
import 'package:furqan/features/settings/presentation/screens/edit_profile_view.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/features/settings/presentation/widgets/dialogs/rate_dialog.dart';
import 'package:furqan/features/settings/presentation/widgets/downloaded_ayah_card.dart';
import 'package:furqan/features/settings/presentation/widgets/downloaded_surah_card.dart';
import 'package:furqan/features/settings/presentation/widgets/islamic_ayah_card.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

import 'package:furqan/features/settings/presentation/widgets/mini_stat.dart';
import 'package:furqan/features/settings/presentation/widgets/section_title.dart';
import 'package:furqan/features/settings/presentation/widgets/switch_row.dart';
import 'package:furqan/features/settings/presentation/widgets/settings_divider.dart';
import 'package:furqan/features/settings/presentation/widgets/quick_action_btn.dart';
import 'package:furqan/features/settings/presentation/widgets/dialogs/feedback_dialog.dart';

// Commented out: About FurQan dialog import
// import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/about_dialog.dart'
//     as settings_dialogs;
import 'package:share_plus/share_plus.dart';
import 'package:furqan/features/settings/presentation/widgets/dialogs/privacy_dialog.dart';
import 'package:home_widget/home_widget.dart';

import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_state.dart';
import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final String fontSize;
  final Function(String) onFontSizeChanged;

  const SettingsScreen({
    super.key,
    required this.toggleTheme,
    required this.fontSize,
    required this.onFontSizeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Navigation State
  String _activeTab = 'general'; // 'general', 'bookmarks', or 'downloaded'
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    GlobalAudioManager().registerPlayer(_audioPlayer, 'settings_player');
    _getUserData();
    _loadBookmarkedAyahs();
    _loadDownloadedVerses();
    _loadPersistentPrayerSettings();
  }

  bool _isPersistentPrayerEnabled = true;

  Future<void> _loadPersistentPrayerSettings() async {
    final enabled = await PrayerNotificationService().isEnabled();
    if (mounted) {
      setState(() {
        _isPersistentPrayerEnabled = enabled;
      });
    }
  }

  Future<void> _togglePersistentPrayer(bool value) async {
    setState(() {
      _isPersistentPrayerEnabled = value;
    });
    await PrayerNotificationService().setEnabled(value);
  }

  @override
  void dispose() {
    _pageController.dispose();
    GlobalAudioManager().unregisterPlayer('settings_player');
    _audioPlayer.dispose();
    super.dispose();
  }

  String? userName;
  String? userPhoto;
  String? userEmail;
  String? userBio;
  Map<String, String> reciters = {};
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Bookmarked Ayahs Data
  List<LikedAyahDisplay> _bookmarkedAyahs = [];
  bool _isLoadingBookmarks = false;
  final GlobalKey<AnimatedListState> _bookmarkedAyahsListKey =
      GlobalKey<AnimatedListState>();

  // Downloaded Verses Data
  List<LikedAyahDisplay> _downloadedVerses = [];
  bool _isLoadingDownloaded = false;

  // Downloaded Surahs Data
  List<DownloadedSurah> _downloadedSurahs = [];
  final SurahDownloadService _surahDownloadService =
      SurahDownloadService.instance;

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
      setState(() {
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
    if (_isLoadingBookmarks) return;

    setState(() {
      _isLoadingBookmarks = true;
    });

    try {
      final likedAyahsDataSource = sl<LikedAyahsDataSource>();
      final readingLocalDataSource = sl<ReadingLocalDataSource>();

      // Get the bookmarked ayahs map: {"1": [1, 5, 10], "2": [3, 7]}
      final likedMap = await likedAyahsDataSource.getLikedAyahs();

      final List<LikedAyahDisplay> displayList = [];

      // For each surah with bookmarked ayahs
      for (final entry in likedMap.entries) {
        final surahIndex = entry.key;
        final verseNumbers = entry.value;

        if (verseNumbers.isEmpty) continue;

        try {
          // Get the surah data
          final surah = await readingLocalDataSource.getSurah(surahIndex);

          // For each bookmarked verse in this surah
          for (final verseNumber in verseNumbers) {
            // Find the verse in the surah
            final verse = surah.verses.firstWhere(
              (v) => v.verseNumber == verseNumber,
              orElse: () => surah.verses.first,
            );

            // Get surah meta forname
            final allMeta = await readingLocalDataSource.getAllSurahMeta();
            final surahMeta = allMeta.firstWhere(
              (m) => int.parse(m.index) == int.parse(surahIndex),
              orElse: () => allMeta.first,
            );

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

      setState(() {
        _bookmarkedAyahs = displayList;
        _isLoadingBookmarks = false;
      });
    } catch (e) {
      log('Error loading bookmarked ayahs: $e');
      setState(() {
        _isLoadingBookmarks = false;
      });
    }
  }

  Future<void> _loadDownloadedVerses() async {
    if (_isLoadingDownloaded) return;

    setState(() {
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

      setState(() {
        _downloadedVerses = displayList;
        _isLoadingDownloaded = false;
      });
    } catch (e) {
      log('Error listing cached verses: $e');
      setState(() {
        _isLoadingDownloaded = false;
      });
    }
  }

  Future<void> _loadDownloadedSurahs() async {
    try {
      final surahs = await _surahDownloadService.getDownloadedSurahs();
      if (mounted) {
        setState(() {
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
      setState(() {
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
      setState(() {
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
        setState(() {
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

      setState(() {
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

      setState(() {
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

      setState(() {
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

  Widget _buildAnimatedAyahCard(
    LikedAyahDisplay ayah,
    Animation<double> animation,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-1.0, 0.0),
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
      child: FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          child: IslamicAyahCard(
            ayah: ayah,
            isDark: isDark,
            onToggleExpand: () {},
            onUnlike: () {},
          ),
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    // Determine colors based on theme passed from parent
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor =
        (isDark ? Colors.blueGrey[400] : Colors.blueGrey[500]) ??
        Colors.blueGrey;
    final cardColor = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.5)
        : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.05);

    final isArabic = context.locale.languageCode == 'ar';

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
              child: _buildHeader(isDark, textColor, isArabic, responsive),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    if (index == 0) _activeTab = 'general';
                    if (index == 1) _activeTab = 'bookmarks';
                    if (index == 2) _activeTab = 'downloaded';
                  });
                },
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.sp(24),
                    ),
                    child: _buildGeneralContent(
                      isDark,
                      textColor,
                      subTextColor,
                      cardColor,
                      borderColor,
                      isArabic,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.sp(24),
                    ),
                    child: _buildBookmarksContent(
                      isDark,
                      textColor,
                      subTextColor,
                      cardColor,
                      borderColor,
                      isArabic,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.sp(24),
                    ),
                    child: _buildDownloadedContent(
                      isDark,
                      textColor,
                      subTextColor,
                      cardColor,
                      borderColor,
                      isArabic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    bool isDark,
    Color textColor,
    bool isArabic,
    Responsive responsive,
  ) {
    final isLandscape = responsive.isLandscape;
    final titleSize = isLandscape ? 20.0 : responsive.fontSize(28);
    final topPadding = isLandscape ? 12.0 : responsive.sp(24);
    final bottomSpacing = isLandscape ? 12.0 : responsive.sp(24);

    // Determine the animated position index based on `_activeTab`
    int activeIndex = 0;
    if (_activeTab == 'bookmarks') activeIndex = 1;
    if (_activeTab == 'downloaded') activeIndex = 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: topPadding),
        // Title
        Text(
          'settings_title'.tr(),
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w900,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            color: textColor,
            letterSpacing: isArabic ? 0 : 0.5,
          ),
        ),
        SizedBox(height: isLandscape ? 12 : responsive.sp(24)),

        // Glassmorphic Premium Tab Bar
        LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = (constraints.maxWidth - 12) / 3;

            return Container(
              height: isLandscape ? 40 : 54,
              padding: const EdgeInsets.all(6),

              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(responsive.radius(14)),
                  bottomLeft: Radius.circular(responsive.radius(14)),
                ),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.05),
                ),
                boxShadow: [
                  if (!isDark)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Stack(
                children: [
                  // Animated sliding background
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.fastOutSlowIn,
                    left: isArabic ? null : activeIndex * tabWidth,
                    right: isArabic ? activeIndex * tabWidth : null,
                    width: tabWidth,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tab Buttons overlay
                  Row(
                    children: [
                      _buildPremiumTabBtn(
                        'settings_tabs_general'.tr(),
                        0,
                        activeIndex,
                        isArabic,
                        isDark,
                        isLandscape,
                      ),
                      _buildPremiumTabBtn(
                        'settings_tabs_bookmarks'.tr(),
                        1,
                        activeIndex,
                        isArabic,
                        isDark,
                        isLandscape,
                      ),
                      _buildPremiumTabBtn(
                        'settings_tabs_downloaded'.tr(),
                        2,
                        activeIndex,
                        isArabic,
                        isDark,
                        isLandscape,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        SizedBox(height: bottomSpacing),
      ],
    );
  }

  Widget _buildPremiumTabBtn(
    String label,
    int index,
    int activeIndex,
    bool isArabic,
    bool isDark,
    bool isLandscape,
  ) {
    final isActive = index == activeIndex;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          );
        },
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: isLandscape ? 12.0 : 14.0,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isActive
                  ? Colors.white
                  : (isDark ? Colors.blueGrey[300] : Colors.blueGrey[600]),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }

  // --- TABS CONTENT ---

  Widget _buildGeneralContent(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
    bool isArabic,
  ) {
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        key: const PageStorageKey('general_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          key: const ValueKey('general'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card with User Progress

            // Profile Card with User Progress
            BlocBuilder<UserProgressCubit, UserProgressState>(
              // Only rebuild when progress stats change
              buildWhen: (previous, current) =>
                  previous.isLoading != current.isLoading ||
                  previous.progress?.currentStreak !=
                      current.progress?.currentStreak ||
                  previous.progress?.totalAyahsRead !=
                      current.progress?.totalAyahsRead ||
                  previous.progress?.createdAt != current.progress?.createdAt,
              builder: (context, userState) {
                String? photo = userPhoto;
                String? name = userName;
                int streak = 0;
                int ayahs = 0;
                String readingSince = '';

                streak = userState.progress?.currentStreak ?? 0;
                ayahs = userState.progress?.totalAyahsRead ?? 0;

                final monthKeys = [
                  'month_jan',
                  'month_feb',
                  'month_mar',
                  'month_apr',
                  'month_may',
                  'month_jun',
                  'month_jul',
                  'month_aug',
                  'month_sep',
                  'month_oct',
                  'month_nov',
                  'month_dec',
                ];
                final monthIndex =
                    (userState.progress?.createdAt.month ?? 1) - 1;
                final monthName = monthKeys[monthIndex].tr();
                final year = localizeNumber(
                  userState.progress?.createdAt.year ?? 2024,
                  context,
                );

                readingSince = 'settings_reading_since'.tr(
                  namedArgs: {'date': '$monthName $year'},
                );

                final profileCard = GestureDetector(
                  onTap: () => _navigateToProfileEdit(
                    isDark,
                    textColor,
                    subTextColor,
                    cardColor,
                    borderColor,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    // borderRadius: BorderRadius.only(
                    //   topLeft: Radius.circular(responsive.radius(14)),
                    //   bottomRight: Radius.circular(responsive.radius(14)),
                    // ),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: EdgeInsets.all(responsive.sp(24)),
                        decoration: BoxDecoration(
                          gradient: isDark
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(
                                      0xFF6366F1,
                                    ).withValues(alpha: 0.15),
                                    const Color(
                                      0xFF0F172A,
                                    ).withValues(alpha: 0.8),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.9),
                                    Colors.white.withValues(alpha: 0.6),
                                  ],
                                ),
                          // borderRadius: BorderRadius.only(
                          //   topLeft: Radius.circular(responsive.radius(14)),
                          //   bottomLeft: Radius.circular(responsive.radius(14)),
                          // ),
                          // border: Border.all(
                          //   color: isDark
                          //       ? Colors.white.withValues(alpha: 0.15)
                          //       : Colors.black.withValues(alpha: 0.05),
                          //   width: 1.5,
                          // ),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? const Color(
                                      0xFF6366F1,
                                    ).withValues(alpha: 0.2)
                                  : Colors.black.withValues(alpha: 0.08),
                              blurRadius: responsive.sp(30),
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: responsive.sp(56),
                                  height: responsive.sp(56),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF10B981),
                                      width: responsive.sp(2),
                                    ),
                                    color: (photo == null || photo.isEmpty)
                                        ? const Color(0xFF10B981)
                                        : null,
                                    image: (photo != null && photo.isNotEmpty)
                                        ? DecorationImage(
                                            image:
                                                (photo.startsWith('/') ||
                                                    photo.startsWith('file://'))
                                                ? FileImage(
                                                        File(
                                                          photo.replaceFirst(
                                                            'file://',
                                                            '',
                                                          ),
                                                        ),
                                                      )
                                                      as ImageProvider
                                                : NetworkImage(photo),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: (photo == null || photo.isEmpty)
                                      ? Center(
                                          child: Text(
                                            (name != null && name.isNotEmpty)
                                                ? name
                                                      .substring(0, 1)
                                                      .toUpperCase()
                                                : 'U',
                                            style: TextStyle(
                                              fontSize: responsive.fontSize(24),
                                              fontWeight: FontWeight.bold,
                                              fontFamily: isArabic
                                                  ? 'IBM Plex Sans Arabic'
                                                  : null,
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                                SizedBox(width: responsive.sp(16)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name ?? 'common_user'.tr(),
                                        style: TextStyle(
                                          fontSize: responsive.fontSize(18),
                                          fontWeight: FontWeight.bold,
                                          fontFamily: isArabic
                                              ? 'IBM Plex Sans Arabic'
                                              : null,
                                          color: textColor,
                                        ),
                                      ),
                                      Text(
                                        readingSince,
                                        style: TextStyle(
                                          fontSize: responsive.fontSize(12),
                                          fontFamily: isArabic
                                              ? 'IBM Plex Sans Arabic'
                                              : null,
                                          color: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: responsive.iconSize(16),
                                  color: subTextColor,
                                ),
                              ],
                            ),
                            SizedBox(height: responsive.sp(16)),
                            Row(
                              children: [
                                Expanded(
                                  child: MiniStat(
                                    icon: Icons.local_fire_department_rounded,
                                    label: 'settings_streak_days'.tr(
                                      namedArgs: {
                                        'count': localizeNumber(
                                          streak,
                                          context,
                                        ),
                                      },
                                    ),
                                    color: Colors.orange,
                                    isDark: isDark,
                                  ),
                                ),
                                SizedBox(width: responsive.sp(12)),
                                Expanded(
                                  child: MiniStat(
                                    icon: Icons.star_rounded,
                                    label: 'settings_ayahs_count'.tr(
                                      namedArgs: {
                                        'count': localizeNumber(ayahs, context),
                                      },
                                    ),
                                    color: Colors.amber,
                                    isDark: isDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );

                if (isLandscape) {
                  return Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: profileCard),
                          SizedBox(width: responsive.sp(16)),

                          Expanded(
                            flex: 1,
                            child: _buildPreferencesSection(
                              isDark,
                              cardColor,
                              borderColor,
                              responsive,
                              subTextColor,
                              isArabic,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: responsive.sp(24)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildAdhanVoiceSection(
                              isDark,
                              textColor,
                              subTextColor,
                              cardColor,
                              borderColor,
                            ),
                          ),
                          SizedBox(width: responsive.sp(16)),
                          Expanded(
                            child: _buildWidgetSection(
                              isDark,
                              textColor,
                              subTextColor,
                              cardColor,
                              borderColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: responsive.sp(24)),
                      _buildNotificationsSection(
                        isDark,
                        cardColor,
                        borderColor,
                        responsive,
                        subTextColor,
                      ),
                      SizedBox(height: responsive.sp(24)),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      profileCard,
                      SizedBox(height: responsive.sp(24)),
                      _buildAdhanVoiceSection(
                        isDark,
                        textColor,
                        subTextColor,
                        cardColor,
                        borderColor,
                      ),
                      SizedBox(height: responsive.sp(32)),
                      _buildWidgetSection(
                        isDark,
                        textColor,
                        subTextColor,
                        cardColor,
                        borderColor,
                      ),
                      SizedBox(height: responsive.sp(24)),
                      _buildPreferencesSection(
                        isDark,
                        cardColor,
                        borderColor,
                        responsive,
                        subTextColor,
                        isArabic,
                      ),
                      SizedBox(height: responsive.sp(24)),
                      _buildNotificationsSection(
                        isDark,
                        cardColor,
                        borderColor,
                        responsive,
                        subTextColor,
                      ),
                      SizedBox(height: responsive.sp(24)),
                      // _buildAdhanVoiceSection(
                      //   isDark,
                      //   textColor,
                      //   subTextColor,
                      //   cardColor,
                      //   borderColor,
                      // ),
                    ],
                  );
                }
              },
            ),

            SizedBox(height: responsive.sp(24)),

            // Quick Actions Grid
            SectionTitle(
              title: 'settings_quick_actions_title'.tr().toUpperCase(),
              color: subTextColor,
            ),
            GridView.count(
              crossAxisCount: isLandscape ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: responsive.sp(12),
              crossAxisSpacing: responsive.sp(12),
              childAspectRatio: 2.2,
              children: [
                QuickActionBtn(
                  label: 'settings_quick_actions_bookmarked_ayahs'.tr(),
                  icon: Icons.bookmark_rounded,
                  gradient: const [Color(0xFF059669), Color(0xFF10B981)],
                  onTap: () {
                    _pageController.animateToPage(
                      1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
                QuickActionBtn(
                  label: 'settings_quick_actions_feedback'.tr(),
                  icon: Icons.chat_bubble_rounded,
                  gradient: const [Colors.blue, Colors.lightBlue],
                  onTap: () => showFeedbackDialog(context, isDark),
                ),
                QuickActionBtn(
                  label: 'settings_quick_actions_rate_app'.tr(),
                  icon: Icons.star_rounded,
                  gradient: const [Colors.amber, Colors.orange],
                  onTap: () => showRateDialog(context, isDark),
                ),
                QuickActionBtn(
                  label: 'settings_quick_actions_privacy'.tr(),
                  icon: Icons.shield_rounded,
                  gradient: const [Colors.teal, Colors.tealAccent],
                  onTap: () => showPrivacyDialog(context, isDark),
                ),

                QuickActionBtn(
                  label: 'settings_quick_actions_add_widget'
                      .tr(), // "Add Widget" (Prayer)
                  icon: Icons.access_time_filled_rounded,
                  gradient: const [Color(0xFF7C3AED), Color(0xFFA78BFA)],
                  onTap: () => _pinPrayerWidget(context, isDark),
                ),

                // QuickActionBtn(
                //   label: 'settings_add_azkar_widget'.tr(),
                //   icon: Icons.mosque_rounded,
                //   gradient: const [Color(0xFF10B981), Color(0xFF34D399)],
                //   onTap: () => _pinAzkarWidget(context, isDark),
                // ),
                QuickActionBtn(
                  label: 'settings_quick_actions_share_app'.tr(),
                  icon: Icons.share_rounded,
                  gradient: const [Colors.indigo, Colors.indigoAccent],
                  onTap: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            'Check out FurQan - Your Ultimate Quranic Companion!\n'
                            'Read, listen, and explore the Holy Quran with translations, prayer times, and more.\n\n'
                            'Download now: https://play.google.com/store/apps/details?id=com.sofiiiaaan.furqan',
                        subject: 'FurQan App',
                      ),
                    );
                  },
                ),
              ],
            ),
            // Extra spacing for quick actions to breathe
            SizedBox(height: responsive.sp(40)),
            // App version footer
            Center(
              child: Text(
                'settings_app_version'.tr(),
                style: TextStyle(
                  fontSize: responsive.fontSize(12),
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: subTextColor.withValues(alpha: 0.6),
                ),
              ),
            ),
            //SizedBox(height: responsive.sp(8)),
            //Center(
            //  child: Text(
            //    'settings_made_with_love'.tr(),
            //    style: TextStyle(
            //      fontSize: responsive.fontSize(11),
            //      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            //      color: subTextColor.withValues(alpha: 0.5),
            //    ),
            //  ),
            //),
            // Bottom spacing for nav bar
            SizedBox(height: responsive.sp(120)),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesSection(
    bool isDark,
    Color cardColor,
    Color borderColor,
    Responsive responsive,
    Color subTextColor,
    bool isArabic,
  ) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      // Only rebuild when preferences change
      buildWhen: (previous, current) =>
          previous.preferences != current.preferences,
      builder: (context, settingsState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title: 'settings_preferences'.tr().toUpperCase(),
              color: subTextColor,
            ),
            _buildPremiumGlassContainer(
              isDark: isDark,
              responsive: responsive,
              child: Column(
                children: [
                  _buildLanguageSelector(isDark, isArabic),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_appearance_dark_mode'.tr(),
                    icon: isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    iconColor: isDark
                        ? const Color(0xFF8B5CF6)
                        : const Color(0xFFF59E0B),
                    value: isDark,
                    onChanged: (v) => context.read<ThemeCubit>().toggleTheme(),
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_audio_language_auto_play_next'.tr(),
                    icon: Icons.playlist_play_rounded,
                    iconColor: const Color(0xFF3B82F6),
                    value: settingsState.preferences.autoPlay,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updatePreferences(autoPlay: v),
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_background_animations'.tr(),
                    icon: Icons.animation_rounded,
                    iconColor: const Color(0xFFEC4899),
                    value: sl<Prefs>().animationsEnabled,
                    onChanged: (v) {
                      sl<Prefs>().saveAnimationsEnabled(v);
                      setState(() {}); // Trigger rebuild
                    },
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_background_decorations'.tr(),
                    icon: Icons.auto_awesome_rounded,
                    iconColor: const Color(0xFF10B981),
                    value: sl<Prefs>().decorationsEnabled,
                    onChanged: (v) {
                      sl<Prefs>().saveDecorationsEnabled(v);
                      setState(() {}); // Trigger rebuild
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationsSection(
    bool isDark,
    Color cardColor,
    Color borderColor,
    Responsive responsive,
    Color subTextColor,
  ) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      // Only rebuild when notification preferences change
      buildWhen: (previous, current) =>
          previous.preferences.prayerNotifications !=
              current.preferences.prayerNotifications ||
          previous.preferences.readingNotifications !=
              current.preferences.readingNotifications ||
          previous.preferences.dailyChallengesNotifications !=
              current.preferences.dailyChallengesNotifications,
      builder: (context, settingsState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title: 'settings_notifications'.tr().toUpperCase(),
              color: subTextColor,
            ),
            _buildPremiumGlassContainer(
              isDark: isDark,
              responsive: responsive,
              child: Column(
                children: [
                  SwitchRow(
                    label: 'settings_notifications_prayer_reminders'.tr(),
                    icon: Icons.notifications_active_rounded,
                    iconColor: const Color(0xFFFACC15), // Yellow
                    value: settingsState.preferences.prayerNotifications,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updatePreferences(prayerNotifications: v),
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_ongoing_prayer_notification'.tr(),
                    subtitle: 'settings_ongoing_prayer_notification_desc'.tr(),
                    icon: Icons.timer_rounded,
                    iconColor: const Color(0xFFF97316), // Orange
                    value: _isPersistentPrayerEnabled,
                    onChanged: _togglePersistentPrayer,
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_notifications_reading_reminders'.tr(),
                    icon: Icons.menu_book_rounded,
                    iconColor: const Color(0xFF0EA5E9), // Light Blue
                    value: settingsState.preferences.readingNotifications,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updatePreferences(readingNotifications: v),
                    isDark: isDark,
                  ),
                  // SettingsDivider(isDark: isDark),
                  // SwitchRow(
                  //   label: 'settings_notifications_challenge_updates'.tr(),
                  //   icon: Icons.emoji_events_rounded,
                  //   iconColor: const Color(0xFF8B5CF6), // Purple
                  //   value:
                  //       settingsState.preferences.dailyChallengesNotifications,
                  //   onChanged: (v) => context
                  //       .read<SettingsCubit>()
                  //       .updatePreferences(dailyChallengesNotifications: v),
                  //   isDark: isDark,
                  // ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAdhanVoiceSection(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    final responsive = Responsive(context);
    final isCompact = responsive.isLandscape;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'settings_adhan_voice_title'.tr().toUpperCase(),
          color: subTextColor,
        ),
        _buildPremiumGlassContainer(
          isDark: isDark,
          responsive: responsive,
          padding: EdgeInsets.zero,
          child: ListTile(
            dense: isCompact,
            minLeadingWidth: isCompact ? 28 : 36,
            contentPadding: EdgeInsets.symmetric(
              horizontal: isCompact ? 12 : 16,
              vertical: isCompact ? 4 : 8,
            ),
            leading: Icon(
              Icons.volume_up,
              color: const Color(0xFF059669),
              size: isCompact ? 20 : responsive.iconSize(24),
            ),
            title: Text(
              'settings_adhan_voice_title'.tr(),
              style: TextStyle(
                color: textColor,
                fontSize: isCompact ? 14 : responsive.fontSize(16),
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              'settings_adhan_voice_subtitle'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: subTextColor,
                fontSize: isCompact ? 11 : responsive.fontSize(12),
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: subTextColor,
              size: isCompact ? 20 : responsive.iconSize(24),
            ),
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (context) => const AdhanVoiceSelectionScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookmarksContent(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
    bool isArabic,
  ) {
    final responsive = Responsive(context);
    // Show loading state
    if (_isLoadingBookmarks) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: responsive.sp(60)),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark
                            ? const Color(0xFF10B981)
                            : const Color(0xFF047857),
                      ),
                    ),
                    SizedBox(height: responsive.sp(16)),
                    Text(
                      'settings_loading_bookmarks'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Show empty state
    if (_bookmarkedAyahs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: responsive.sp(60)),
                  child: Column(
                    children: [
                      // Beautiful empty state with Islamic touch
                      Container(
                        padding: EdgeInsets.all(responsive.sp(24)),
                        decoration: BoxDecoration(
                          gradient: isDark
                              ? LinearGradient(
                                  colors: [
                                    const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.1),
                                    const Color(
                                      0xFFD4AF37,
                                    ).withValues(alpha: 0.05),
                                  ],
                                )
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFFF0FDF4),
                                    Color(0xFFFFFBEB),
                                  ],
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.bookmark_border_rounded,
                          size: responsive.iconSize(64),
                          color: isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF059669),
                        ),
                      ),
                      SizedBox(height: responsive.sp(24)),
                      Text(
                        'settings_bookmarks_empty_title'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(20),
                          fontWeight: FontWeight.bold,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        'settings_bookmarks_empty_message'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: subTextColor,
                        ),
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        'settings_bookmarks_hint'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(12),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: subTextColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show bookmarked ayahs list
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: CustomScrollView(
        key: const PageStorageKey('bookmarks_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Padding top
          SliverToBoxAdapter(child: SizedBox(height: responsive.sp(12))),
          // Remove All button
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: responsive.sp(12)),
              child: Align(
                alignment: isArabic
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _removeAllBookmarkedAyahs,
                  icon: Icon(
                    Icons.delete_sweep_rounded,
                    size: responsive.iconSize(18),
                    color: Colors.red[400],
                  ),
                  label: Text(
                    'settings_remove_all'.tr(),
                    style: TextStyle(
                      color: Colors.red[400],
                      fontSize: responsive.fontSize(13),
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // List of bookmarked ayahs
          SliverPadding(
            padding: EdgeInsets.only(bottom: responsive.sp(120)),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final ayah = _bookmarkedAyahs[index];
                return IslamicAyahCard(
                  ayah: ayah,
                  isDark: isDark,
                  onToggleExpand: () {
                    setState(() {
                      ayah.isExpanded = !ayah.isExpanded;
                    });
                  },
                  onUnlike: () => _unbookmarkAyah(ayah),
                  onTap: () {
                    final surahIndex = int.parse(ayah.surahIndex);
                    // Open Mode Selection for the bookmarked ayah
                    // Note: verseNumber maps directly to array index since Bismillah
                    // is at index 0 with verseNumber 0, so verse N is at index N
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => ModeSelectionScreen(
                          surahNumber: surahIndex,
                          surahName: ayah.surahName,
                          initialAyahNumber: ayah.verseNumber,
                        ),
                      ),
                    );
                  },
                );
              }, childCount: _bookmarkedAyahs.length),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadedContent(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
    bool isArabic,
  ) {
    final responsive = Responsive(context);

    if (_isLoadingDownloaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: responsive.sp(60)),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark
                            ? const Color(0xFF10B981)
                            : const Color(0xFF047857),
                      ),
                    ),
                    SizedBox(height: responsive.sp(16)),
                    Text(
                      'settings_loading_downloaded'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_downloadedVerses.isEmpty && _downloadedSurahs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: responsive.sp(60)),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(responsive.sp(24)),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF10B981).withValues(alpha: 0.1)
                              : const Color(0xFFF0FDF4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.download_for_offline_rounded,
                          size: responsive.iconSize(64),
                          color: isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF059669),
                        ),
                      ),
                      SizedBox(height: responsive.sp(24)),
                      Text(
                        'settings_downloaded_empty_title'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(20),
                          fontWeight: FontWeight.bold,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        'settings_downloaded_empty_message'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: CustomScrollView(
        key: const PageStorageKey('downloaded_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Padding top
          SliverToBoxAdapter(child: SizedBox(height: responsive.sp(12))),

          // Downloaded Surahs Section
          if (_downloadedSurahs.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  top: responsive.sp(8),
                  bottom: responsive.sp(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.music_note_rounded,
                            color: const Color(0xFF10B981),
                            size: responsive.iconSize(20),
                          ),
                          SizedBox(width: responsive.sp(8)),
                          Flexible(
                            child: Text(
                              isArabic ? 'السور المحملة' : 'Downloaded Surahs',
                              style: TextStyle(
                                fontSize: responsive.fontSize(16),
                                fontWeight: FontWeight.bold,
                                fontFamily: isArabic
                                    ? 'IBM Plex Sans Arabic'
                                    : null,
                                color: textColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: responsive.sp(8)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_downloadedSurahs.length}',
                              style: TextStyle(
                                fontSize: responsive.fontSize(12),
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _removeAllDownloadedSurahs,
                      icon: Icon(
                        Icons.delete_sweep_rounded,
                        size: responsive.iconSize(16),
                        color: Colors.red[400],
                      ),
                      label: Text(
                        isArabic ? 'حذف الكل' : 'Remove All',
                        style: TextStyle(
                          color: Colors.red[400],
                          fontSize: responsive.fontSize(12),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Grouped reciter → moshaf → surahs
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) {
                  // Build: { reciterName: { moshafId: [surahs] } }
                  final grouped = <String, Map<int, List<DownloadedSurah>>>{};
                  for (final s in _downloadedSurahs) {
                    grouped.putIfAbsent(s.reciterName, () => {});
                    grouped[s.reciterName]!.putIfAbsent(s.moshafId, () => []);
                    grouped[s.reciterName]![s.moshafId]!.add(s);
                  }

                  return Column(
                    children: grouped.entries.map((reciterEntry) {
                      final reciterName = reciterEntry.key;
                      final moshafs = reciterEntry.value;
                      final allReciterSurahs = moshafs.values
                          .expand((l) => l)
                          .toList();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            key: PageStorageKey('reciter_$reciterName'),
                            initiallyExpanded: true,
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF10B981),
                              radius: 18,
                              child: Text(
                                reciterName.isNotEmpty
                                    ? reciterName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    reciterName,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: responsive.fontSize(15),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${allReciterSurahs.length}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () =>
                                      _deleteGroupSurahs(allReciterSurahs),
                                  child: Icon(
                                    Icons.delete_sweep_rounded,
                                    size: 20,
                                    color: Colors.red[400],
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                            ),
                            children: moshafs.entries.map((moshafEntry) {
                              final moshafSurahs = moshafEntry.value
                                ..sort(
                                  (a, b) =>
                                      a.surahNumber.compareTo(b.surahNumber),
                                );
                              final sample = moshafSurahs.first;
                              final moshafDisplay =
                                  isArabic && sample.moshafNameAr.isNotEmpty
                                  ? sample.moshafNameAr
                                  : sample.moshafName;

                              return Padding(
                                padding: const EdgeInsets.only(
                                  left: 8,
                                  right: 8,
                                  bottom: 4,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.03)
                                        : Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.06)
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      dividerColor: Colors.transparent,
                                    ),
                                    child: ExpansionTile(
                                      key: PageStorageKey(
                                        'reciter_${reciterName}_moshaf_${moshafEntry.key}',
                                      ),
                                      tilePadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 2,
                                      ),
                                      leading: Icon(
                                        Icons.album_rounded,
                                        color: const Color(
                                          0xFF10B981,
                                        ).withValues(alpha: 0.8),
                                        size: 18,
                                      ),
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              moshafDisplay,
                                              style: TextStyle(
                                                color: textColor,
                                                fontSize: responsive.fontSize(
                                                  13,
                                                ),
                                                fontWeight: FontWeight.w600,
                                                fontFamily: isArabic
                                                    ? 'IBM Plex Sans Arabic'
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF10B981,
                                              ).withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${moshafSurahs.length}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF10B981),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          GestureDetector(
                                            onTap: () => _deleteGroupSurahs(
                                              moshafSurahs,
                                            ),
                                            child: Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: Colors.red[400],
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                      ),
                                      children: moshafSurahs
                                          .map(
                                            (surah) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                              child: DownloadedSurahCard(
                                                surah: surah,
                                                isDark: isDark,
                                                onDelete: () =>
                                                    _deleteDownloadedSurah(
                                                      surah,
                                                    ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: responsive.sp(24))),
          ],

          // Downloaded Verses Section
          // if (_downloadedVerses.isNotEmpty) ...[
          //   SliverToBoxAdapter(
          //     child: Padding(
          //       padding: EdgeInsets.only(bottom: responsive.sp(12)),
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: [
          //           Row(
          //             children: [
          //               Icon(
          //                 Icons.format_quote_rounded,
          //                 color: const Color(0xFF10B981),
          //                 size: responsive.iconSize(20),
          //               ),
          //               SizedBox(width: responsive.sp(8)),
          //               Text(
          //                 isArabic ? 'الآيات المحملة' : 'Downloaded Verses',
          //                 style: TextStyle(
          //                   fontSize: responsive.fontSize(16),
          //                   fontWeight: FontWeight.bold,
          //                   fontFamily: isArabic
          //                       ? 'IBM Plex Sans Arabic'
          //                       : null,
          //                   color: textColor,
          //                 ),
          //               ),
          //               SizedBox(width: responsive.sp(8)),
          //               Container(
          //                 padding: const EdgeInsets.symmetric(
          //                   horizontal: 8,
          //                   vertical: 2,
          //                 ),
          //                 decoration: BoxDecoration(
          //                   color: const Color(
          //                     0xFF10B981,
          //                   ).withValues(alpha: 0.15),
          //                   borderRadius: BorderRadius.circular(10),
          //                 ),
          //                 child: Text(
          //                   '${_downloadedVerses.length}',
          //                   style: TextStyle(
          //                     fontSize: responsive.fontSize(12),
          //                     fontWeight: FontWeight.bold,
          //                     color: const Color(0xFF10B981),
          //                   ),
          //                 ),
          //               ),
          //             ],
          //           ),
          //           TextButton.icon(
          //             onPressed: _removeAllDownloadedVerses,
          //             icon: Icon(
          //               Icons.delete_sweep_rounded,
          //               size: responsive.iconSize(16),
          //               color: Colors.red[400],
          //             ),
          //             label: Text(
          //               isArabic ? 'حذف الكل' : 'Remove All',
          //               style: TextStyle(
          //                 color: Colors.red[400],
          //                 fontSize: responsive.fontSize(12),
          //                 fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ],

          // List of downloaded ayahs
          if (_downloadedVerses.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.only(bottom: responsive.sp(120)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final ayah = _downloadedVerses[index];
                  return DownloadedAyahCard(
                    ayah: ayah,
                    isDark: isDark,
                    player: _audioPlayer,
                    onDelete: () => _removeDownloadedVerse(ayah),
                  );
                }, childCount: _downloadedVerses.length),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(bool isDark, bool isArabic) {
    const activeColor = Color(0xFFEAB308); // Yellow/Gold for language
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: activeColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.language_rounded,
            color: activeColor,
            size: 20,
          ),
        ),
        title: Text(
          'settings_language'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            color: isDark ? Colors.blueGrey[100] : Colors.blueGrey[800],
          ),
        ),
        trailing: _buildTwoStateLanguageSwitch(isDark, isArabic),
      ),
    );
  }

  Widget _buildTwoStateLanguageSwitch(bool isDark, bool isArabic) {
    const activeColor = Color(0xFF10B981);

    return GestureDetector(
      onTap: () {
        context.read<LocaleCubit>().toggleLocale(context);
      },
      child: Container(
        height: 44,
        width: 140,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.grey.shade300,
          ),
        ),
        child: Stack(
          children: [
            // Sliding Indicator
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              alignment: isArabic
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                width: 70, // Half of 140
                height: double.infinity,
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // Labels
            Row(
              textDirection: ui.TextDirection.ltr,
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: !isArabic
                            ? Colors.white
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                      child: const Text('English'),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'IBM Plex Sans Arabic',
                        color: isArabic
                            ? Colors.white
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                      child: const Text('العربية'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWidgetSection(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    final responsive = Responsive(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'settings_quick_actions_add_widget'.tr(),
          color: subTextColor,
        ),
        _buildWidgetItem(
          title: 'settings_quick_actions_add_widget'.tr(),
          subtitle: 'settings_widget_subtitle'.tr(),
          icon: Icons.access_time_filled_rounded,
          cardColor: cardColor,
          borderColor: borderColor,
          textColor: textColor,
          subTextColor: subTextColor,
          accentColor: const Color(0xFF0EA5A4),
          onTap: () => _pinPrayerWidget(context, isDark),
          responsive: responsive,
        ),
        // const SizedBox(height: 12),
        // _buildWidgetItem(
        //   title: 'settings_add_azkar_widget'.tr(),
        //   subtitle: 'settings_add_azkar_widget_subtitle'.tr(),
        //   icon: Icons.mosque_rounded,
        //   cardColor: cardColor,
        //   borderColor: borderColor,
        //   textColor: textColor,
        //   subTextColor: subTextColor,
        //   accentColor: const Color(0xFF10B981), // Green style for Azkar
        //   onTap: () => _pinAzkarWidget(context, isDark),
        //   responsive: responsive,
        // ),
      ],
    );
  }

  Widget _buildWidgetItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color accentColor,
    required VoidCallback onTap,
    required Responsive responsive,
  }) {
    final isCompact = responsive.isLandscape;
    final iconSize = isCompact ? 18.0 : responsive.iconSize(22);
    final titleFont = isCompact ? 14.0 : responsive.fontSize(16);
    final subtitleFont = isCompact ? 11.0 : responsive.fontSize(12);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(responsive.radius(20)),
      onTap: onTap,
      child: _buildPremiumGlassContainer(
        isDark: isDark,
        responsive: responsive,
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 16,
          vertical: isCompact ? 10 : 14,
        ),
        child: Row(
          children: [
            Container(
              width: isCompact ? 34 : 42,
              height: isCompact ? 34 : 42,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: iconSize),
            ),
            SizedBox(width: isCompact ? 10 : 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: titleFont,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: isCompact ? 2 : 4),
                  Text(
                    subtitle,
                    maxLines: isCompact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: subtitleFont,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: isCompact ? 8 : 10),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 10 : 12,
                vertical: isCompact ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'common_add'.tr(),
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                  fontSize: isCompact ? 10 : responsive.fontSize(11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumGlassContainer({
    required Widget child,
    required bool isDark,
    required Responsive responsive,
    double borderRadius = 24.0,
    EdgeInsetsGeometry? padding,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(responsive.radius(borderRadius)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding ?? EdgeInsets.all(responsive.sp(16)),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F172A).withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(
              responsive.radius(borderRadius),
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.05),
              width: 1.5,
            ),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: responsive.sp(20),
                  offset: const Offset(0, 10),
                ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
