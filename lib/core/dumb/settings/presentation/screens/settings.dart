import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/core/dumb/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/core/dumb/reading/data/data_source/remote/liked_ayahs_remote_data_source.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/core/dumb/settings/data/models/liked_ayah_display.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/islamic_ayah_card.dart';
import 'package:furqan/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/settings_state.dart';
import 'package:furqan/core/dumb/settings/presentation/screens/edit_profile_view.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/downloaded_ayah_card.dart';
import 'package:just_audio/just_audio.dart';

import 'package:furqan/core/dumb/settings/presentation/widgets/mini_stat.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/tab_button.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/section_title.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/switch_row.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/settings_divider.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/quick_action_btn.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/feedback_dialog.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/rate_dialog.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/about_dialog.dart'
    as settings_dialogs;
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/privacy_dialog.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/signout_dialog.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_state.dart';
import 'package:get/get_navigation/src/routes/default_route.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final String fontSize;
  final Function(String) onFontSizeChanged;

  final VoidCallback? onLogout;

  const SettingsScreen({
    super.key,
    required this.toggleTheme,
    required this.fontSize,
    required this.onFontSizeChanged,
    this.onLogout,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Navigation State
  String _activeTab = 'general'; // 'general', 'liked', or 'downloaded'

  String? userName;
  String? userPhoto;
  String? userEmail;
  String? userBio;
  Map<String, String> reciters = {};
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Liked Ayahs Data
  List<LikedAyahDisplay> _likedAyahs = [];
  bool _isLoadingLikedAyahs = false;
  final GlobalKey<AnimatedListState> _likedAyahsListKey =
      GlobalKey<AnimatedListState>();

  // Downloaded Verses Data
  List<LikedAyahDisplay> _downloadedVerses = [];
  bool _isLoadingDownloaded = false;

  Future<void> _getUserData() async {
    final prefs = sl<Prefs>();
    final name = prefs.name;
    final photo = prefs.photo;
    final email = prefs.email;
    final bio = prefs.bio;

    setState(() {
      userName = name;
      userPhoto = photo;
      userEmail = email;
      userBio = bio;
    });
  }

  Future<void> _refreshData() async {
    await _getUserData();
    await _loadLikedAyahs();
    await _loadDownloadedVerses();
    if (mounted) {
      context.read<SettingsCubit>().refresh();
    }
  }

  Future<void> _loadLikedAyahs() async {
    if (_isLoadingLikedAyahs) return;

    setState(() {
      _isLoadingLikedAyahs = true;
    });

    try {
      final likedAyahsDataSource = sl<LikedAyahsRemoteDataSource>();
      final readingLocalDataSource = sl<ReadingLocalDataSource>();

      // Get the liked ayahs map: {"1": [1, 5, 10], "2": [3, 7]}
      final likedMap = await likedAyahsDataSource.getLikedAyahs();

      final List<LikedAyahDisplay> displayList = [];

      // For each surah with liked ayahs
      for (final entry in likedMap.entries) {
        final surahIndex = entry.key;
        final verseNumbers = entry.value;

        if (verseNumbers.isEmpty) continue;

        try {
          // Get the surah data
          final surah = await readingLocalDataSource.getSurah(surahIndex);

          // For each liked verse in this surah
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

      setState(() {
        _likedAyahs = displayList;
        _isLoadingLikedAyahs = false;
      });
    } catch (e) {
      log('Error loading liked ayahs: $e');
      setState(() {
        _isLoadingLikedAyahs = false;
      });
    }
  }

  Future<void> _loadDownloadedVerses() async {
    if (_isLoadingDownloaded) return;

    setState(() {
      _isLoadingDownloaded = true;
    });

    try {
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
            ),
          );
        } catch (e) {
          log('Error loading cached verse: $e');
        }
      }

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

  Future<void> _unlikeAyah(LikedAyahDisplay ayah) async {
    try {
      final likedAyahsDataSource = sl<LikedAyahsRemoteDataSource>();
      await likedAyahsDataSource.toggleAyahLike(
        surahIndex: ayah.surahIndex,
        verseNumber: ayah.verseNumber,
      );

      // Find the index of the ayah to remove
      final index = _likedAyahs.indexWhere(
        (a) =>
            a.surahIndex == ayah.surahIndex &&
            a.verseNumber == ayah.verseNumber,
      );

      if (index != -1) {
        // Remove with animation
        final removedAyah = _likedAyahs[index];
        _likedAyahs.removeAt(index);

        _likedAyahsListKey.currentState?.removeItem(index, (
          context,
          animation,
        ) {
          return _buildAnimatedAyahCard(removedAyah, animation);
        }, duration: const Duration(milliseconds: 400));
      }
    } catch (e) {
      log('Error unliking ayah: $e');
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
    int hasanat = 0;
    int surahs = 0;

    // name = state.userProgress.userName ?? name;
    // email = state.userProgress.email ?? email;
    // bio = state.userProgress.bio;
    // photo = state.userProgress.profileImage ?? photo;
    streak = userState.progress!.bestStreak;
    hasanat = userState.progress!.totalHassanat;
    surahs = userState.progress!.surahsRead;

    await Navigator.of(context).push(
      GetPageRoute(
        page: () => EditProfileView(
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
          hasanat: hasanat,
          surahs: surahs,
        ),
      ),
    );

    // Refresh user data when returning from edit profile
    await _getUserData();
  }

  @override
  void initState() {
    super.initState();
    _getUserData();
    _loadLikedAyahs();
    _loadDownloadedVerses();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine colors based on theme passed from parent
    final isDark = context.watch<ThemeCubit>().isDarkMood();
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark ? Colors.blueGrey[400] : Colors.blueGrey[500];
    final cardColor = isDark
        ? const Color(0xFF0F172A).withOpacity(0.5)
        : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.05);

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent, // Handle bg in parent or Stack
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        // physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              "Settings",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 24),

            // Custom Tab Bar
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  TabButton(
                    label: "General",
                    isActive: _activeTab == 'general',
                    isDark: isDark,
                    onTap: () => setState(() => _activeTab = 'general'),
                  ),
                  TabButton(
                    label: "Liked",
                    isActive: _activeTab == 'liked',
                    isDark: isDark,
                    onTap: () => setState(() => _activeTab = 'liked'),
                  ),
                  TabButton(
                    label: "Downloaded",
                    isActive: _activeTab == 'downloaded',
                    isDark: isDark,
                    onTap: () => setState(() => _activeTab = 'downloaded'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tab Content
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _activeTab == 'general'
                  ? _buildGeneralTab(
                      isDark,
                      textColor,
                      subTextColor!,
                      cardColor,
                      borderColor,
                    )
                  : _activeTab == 'liked'
                  ? _buildLikedTab(
                      isDark,
                      textColor,
                      subTextColor!,
                      cardColor,
                      borderColor,
                    )
                  : _buildDownloadedTab(
                      isDark,
                      textColor,
                      subTextColor!,
                      cardColor,
                      borderColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TABS CONTENT ---

  Widget _buildGeneralTab(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        child: Column(
          key: const ValueKey('general'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card with User Progress
            BlocBuilder<UserProgressCubit, UserProgressState>(
              builder: (context, userState) {
                String? photo = userPhoto;
                String? name = userName;
                int streak = 0;
                int hasanat = 0;
                String readingSince = 'Member since 2024';
                streak = userState.progress?.currentStreak ?? 0;
                hasanat = userState.progress?.totalHassanat ?? 0;
                // Format createdAt if available
                // Format as "Member since Month Year" (e.g., "Member since January 2024")
                final months = [
                  'January',
                  'February',
                  'March',
                  'April',
                  'May',
                  'June',
                  'July',
                  'August',
                  'September',
                  'October',
                  'November',
                  'December',
                ];
                final monthIndex =
                    (userState.progress?.createdAt.month ?? 1) - 1;
                final month = months[monthIndex];
                readingSince =
                    'Member since $month ${userState.progress?.createdAt.year}';

                return GestureDetector(
                  onTap: () => _navigateToProfileEdit(
                    isDark,
                    textColor,
                    subTextColor,
                    cardColor,
                    borderColor,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: isDark
                          ? const LinearGradient(
                              colors: [Color(0xFF312E81), Color(0xFF0F172A)],
                            )
                          : const LinearGradient(
                              colors: [Colors.white, Colors.white],
                            ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(24),
                      ),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF10B981),
                                  width: 2,
                                ),
                                color: (photo == null || photo.isEmpty)
                                    ? const Color(0xFF10B981)
                                    : null,
                                image: (photo != null && photo.isNotEmpty)
                                    ? DecorationImage(
                                        image: NetworkImage(photo),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: (photo == null || photo.isEmpty)
                                  ? Center(
                                      child: Text(
                                        (name != null && name.isNotEmpty)
                                            ? name.substring(0, 1).toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name ?? 'User',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                  Text(
                                    readingSince,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: subTextColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: MiniStat(
                                icon: Icons.local_fire_department_rounded,
                                label: "$streak Days Streak",
                                color: Colors.orange,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: MiniStat(
                                icon: Icons.star_rounded,
                                label: "$hasanat Hasanat",
                                color: Colors.amber,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Preferences Section with BlocBuilder
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, settingsState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(title: "PREFERENCES", color: subTextColor),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          SwitchRow(
                            label: "Dark Mode",
                            value: isDark,
                            onChanged: (v) => widget.toggleTheme(),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Auto Play Audio",
                            value: settingsState.autoPlay,
                            onChanged: (v) =>
                                context.read<SettingsCubit>().toggleAutoPlay(v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Show Translation",
                            value: settingsState.showTranslation,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .toggleShowTranslation(v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          // Animations Toggle
                          SwitchRow(
                            label: "Background Animations",
                            value: sl<Prefs>().animationsEnabled,
                            onChanged: (v) {
                              sl<Prefs>().saveAnimationsEnabled(v);
                              setState(() {}); // Trigger rebuild
                            },
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          // Font Size
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Font Size",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.blueGrey[200]
                                        : Colors.blueGrey[800],
                                  ),
                                ),
                                Row(
                                  children: ['small', 'medium', 'large'].map((
                                    s,
                                  ) {
                                    bool isSelected =
                                        settingsState.fontSize == s;
                                    return GestureDetector(
                                      onTap: () => context
                                          .read<SettingsCubit>()
                                          .updateFontSize(s),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        margin: const EdgeInsets.only(left: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? const Color(0xFF10B981)
                                              : (isDark
                                                    ? Colors.white.withOpacity(
                                                        0.05,
                                                      )
                                                    : Colors.grey[200]),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          s.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? Colors.white
                                                : subTextColor,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Notifications Section with BlocBuilder
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, settingsState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(title: "NOTIFICATIONS", color: subTextColor),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          SwitchRow(
                            label: "Prayer Times",
                            value: settingsState.notificationsPrayer,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updateNotifications(prayer: v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Reading Reminders",
                            value: settingsState.notificationsReading,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updateNotifications(reading: v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Daily Challenges",
                            value: settingsState.notificationsChallenges,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updateNotifications(challenges: v),
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Quick Actions Grid
            SectionTitle(title: "QUICK ACTIONS", color: subTextColor),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: [
                QuickActionBtn(
                  label: "Liked Ayahs",
                  icon: Icons.favorite_rounded,
                  gradient: const [Colors.pinkAccent, Colors.pink],
                  onTap: () => setState(() => _activeTab = 'liked'),
                ),
                QuickActionBtn(
                  label: "Feedback",
                  icon: Icons.chat_bubble_rounded,
                  gradient: const [Colors.blue, Colors.lightBlue],
                  onTap: () => showFeedbackDialog(context, isDark),
                ),
                QuickActionBtn(
                  label: "Rate App",
                  icon: Icons.star_rounded,
                  gradient: const [Colors.amber, Colors.orange],
                  onTap: () => showRateDialog(context, isDark),
                ),
                QuickActionBtn(
                  label: "Privacy Policy",
                  icon: Icons.shield_rounded,
                  gradient: const [Colors.teal, Colors.tealAccent],
                  onTap: () => showPrivacyDialog(context, isDark),
                ),
                QuickActionBtn(
                  label: "About",
                  icon: Icons.info_rounded,
                  gradient: const [Colors.indigo, Colors.purple],
                  onTap: () =>
                      settings_dialogs.showAboutDialog(context, isDark),
                ),
                QuickActionBtn(
                  label: "Sign Out",
                  icon: Icons.logout_rounded,
                  gradient: const [Colors.blueGrey, Colors.grey],
                  onTap: () => showSignOutDialog(context, isDark),
                  isDestructive: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLikedTab(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    // Show loading state
    if (_isLoadingLikedAyahs) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? const Color(0xFF10B981) : const Color(0xFF047857),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Loading liked ayahs...",
                style: TextStyle(fontSize: 12, color: subTextColor),
              ),
            ],
          ),
        ),
      );
    }

    // Show empty state
    if (_likedAyahs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(
                children: [
                  // Beautiful empty state with Islamic touch
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: isDark
                          ? LinearGradient(
                              colors: [
                                const Color(0xFF10B981).withOpacity(0.1),
                                const Color(0xFFD4AF37).withOpacity(0.05),
                              ],
                            )
                          : const LinearGradient(
                              colors: [Color(0xFFF0FDF4), Color(0xFFFFFBEB)],
                            ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite_border_rounded,
                      size: 64,
                      color: isDark
                          ? const Color(0xFF10B981)
                          : const Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "No Liked Ayahs",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Ayahs you like will appear here.",
                    style: TextStyle(fontSize: 14, color: subTextColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tap the ❤️ icon while reading to save ayahs.",
                    style: TextStyle(
                      fontSize: 12,
                      color: subTextColor.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Show liked ayahs with AnimatedList for smooth removal
    // Wrap in LayoutBuilder to get proper constraints for AnimatedList
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use a fixed height based on available space or a reasonable minimum
        final listHeight = constraints.maxHeight > 0
            ? constraints.maxHeight
            : MediaQuery.of(context).size.height * 0.6;

        return SizedBox(
          height: listHeight,
          child: RefreshIndicator(
            onRefresh: _refreshData,
            child: AnimatedList(
              key: _likedAyahsListKey,
              initialItemCount: _likedAyahs.length,
              padding: const EdgeInsets.only(bottom: 20),
              itemBuilder: (context, index, animation) {
                if (index >= _likedAyahs.length) return const SizedBox.shrink();
                final ayah = _likedAyahs[index];
                return SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOut,
                        ),
                      ),
                  child: FadeTransition(
                    opacity: animation,
                    child: IslamicAyahCard(
                      ayah: ayah,
                      isDark: isDark,
                      onToggleExpand: () {
                        setState(() {
                          ayah.isExpanded = !ayah.isExpanded;
                        });
                      },
                      onUnlike: () => _unlikeAyah(ayah),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildDownloadedTab(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    if (_isLoadingDownloaded) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? const Color(0xFF10B981) : const Color(0xFF047857),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Loading downloaded verses...",
                style: TextStyle(fontSize: 12, color: subTextColor),
              ),
            ],
          ),
        ),
      );
    }

    if (_downloadedVerses.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF10B981).withOpacity(0.1)
                          : const Color(0xFFF0FDF4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.download_for_offline_rounded,
                      size: 64,
                      color: isDark
                          ? const Color(0xFF10B981)
                          : const Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "No Downloaded Verses",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Cached verses will appear here for offline reading.",
                    style: TextStyle(fontSize: 14, color: subTextColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _downloadedVerses.length,
          itemBuilder: (context, index) {
            final ayah = _downloadedVerses[index];
            return DownloadedAyahCard(
              ayah: ayah,
              isDark: isDark,
              player: _audioPlayer,
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
