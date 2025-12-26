import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/core/dumb/settings/presentation/cubit/cubit/user_settings_state.dart';
import 'package:furqan/core/dumb/settings/presentation/screens/edit_profile_view.dart';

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
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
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
  String _activeTab = 'general'; // 'general' or 'liked'

  String? userName;
  String? userPhoto;
  String? userEmail;
  String? userBio;
  Map<String, String> reciters = {};

  // Mock Liked Data
  final List<Map<String, dynamic>> _likedAyahs = [];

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

  Future<void> getAvailableReciters() async {
    try {
      final reciters = await context
          .read<ReadingCubit>()
          .getAvailableReciters();
      setState(() {
        this.reciters = reciters;
      });
    } catch (e) {
      log(e.toString());
    }
  }

  Future<void> _refreshData() async {
    await _getUserData();
    await getAvailableReciters();
    if (mounted) {
      context.read<SettingsCubit>().loadSettings();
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
    getAvailableReciters();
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
                  : _buildLikedTab(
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
                streak = userState.progress!.currentStreak;
                hasanat = userState.progress!.totalHassanat;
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
                final month = months[userState.progress!.createdAt.month - 1];
                readingSince =
                    'Member since $month ${userState.progress!.createdAt.year}';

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
                            value: settingsState.preferences.autoPlay,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updatePreferences(autoPlay: v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Show Translation",
                            value: settingsState.preferences.showTranslation,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updatePreferences(showTranslation: v),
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
                                        settingsState.preferences.fontSize == s;
                                    return GestureDetector(
                                      onTap: () => widget.onFontSizeChanged(s),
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
                            value:
                                settingsState.preferences.prayerNotifications,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updatePreferences(prayerNotifications: v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Reading Reminders",
                            value:
                                settingsState.preferences.readingNotifications,
                            onChanged: (v) => context
                                .read<SettingsCubit>()
                                .updatePreferences(readingNotifications: v),
                            isDark: isDark,
                          ),
                          SettingsDivider(isDark: isDark),
                          SwitchRow(
                            label: "Daily Challenges",
                            value: settingsState
                                .preferences
                                .dailyChallengesNotifications,
                            onChanged: (v) =>
                                context.read<SettingsCubit>().updatePreferences(
                                  dailyChallengesNotifications: v,
                                ),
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
    if (_likedAyahs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                Icon(
                  Icons.favorite_border_rounded,
                  size: 48,
                  color: subTextColor,
                ),
                const SizedBox(height: 16),
                Text(
                  "No Liked Ayahs",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  "Ayahs you like will appear here.",
                  style: TextStyle(fontSize: 12, color: subTextColor),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: Column(
        key: const ValueKey('liked'),
        children: _likedAyahs.map((ayah) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${ayah['surah']} • ${ayah['ayah']}",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _likedAyahs.removeWhere(
                            (element) => element['id'] == ayah['id'],
                          );
                        });
                      },
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  ayah['text'],
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 22,
                    height: 1.8,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),
                if (ayah['expanded']) ...[
                  Divider(color: borderColor),
                  const SizedBox(height: 8),
                  Text(
                    ayah['trans'],
                    style: TextStyle(
                      fontSize: 14,
                      color: subTextColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                GestureDetector(
                  onTap: () {
                    setState(() {
                      final index = _likedAyahs.indexOf(ayah);
                      _likedAyahs[index]['expanded'] =
                          !_likedAyahs[index]['expanded'];
                    });
                  },
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ayah['expanded']
                              ? "Hide Translation"
                              : "Show Translation",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: subTextColor,
                          ),
                        ),
                        Icon(
                          ayah['expanded']
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: subTextColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
