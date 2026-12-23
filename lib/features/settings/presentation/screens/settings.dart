import 'package:flutter/foundation.dart' show listEquals;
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

import 'package:furqan/features/reading/data/models/surah_meta_model.dart';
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
import 'package:furqan/core/services/notification_service.dart';

part 'settings_parts/settings_data_actions.dart';
part 'settings_parts/settings_general_tab.dart';
part 'settings_parts/settings_library_tabs.dart';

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
    _loadFajrAlarmSettings();
  }

  bool _isPersistentPrayerEnabled = true;
  bool _isFajrAlarmEnabled = false;
  int _fajrAlarmOffsetMinutes = 15;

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
  int _bookmarkRevision = 0;

  // Drift also emits for reading time and other unrelated progress updates.
  bool _bookmarksChanged(
    UserProgressState previous,
    UserProgressState current,
  ) {
    final before = previous.progress?.likedAyahs ?? const {};
    final after = current.progress?.likedAyahs ?? const {};
    return before.length != after.length ||
        after.entries.any((entry) {
          final old = before[entry.key];
          final next = entry.value;
          return old is! List || next is! List || !listEquals(old, next);
        });
  }

  final GlobalKey<AnimatedListState> _bookmarkedAyahsListKey =
      GlobalKey<AnimatedListState>();

  // Downloaded Verses Data
  List<LikedAyahDisplay> _downloadedVerses = [];
  bool _isLoadingDownloaded = false;

  // Downloaded Surahs Data
  List<DownloadedSurah> _downloadedSurahs = [];
  final SurahDownloadService _surahDownloadService =
      SurahDownloadService.instance;

  void _updateState(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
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

    return BlocListener<UserProgressCubit, UserProgressState>(
      listenWhen: _bookmarksChanged,
      listener: (context, state) => _loadBookmarkedAyahs(),
      child: Scaffold(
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
      ),
    );
  }
}
