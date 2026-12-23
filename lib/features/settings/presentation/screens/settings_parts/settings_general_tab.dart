part of '../settings.dart';

extension _SettingsGeneralTab on _SettingsScreenState {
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
                                      color: FurqanColors.emeraldBright,
                                      width: responsive.sp(2),
                                    ),
                                    color: (photo == null || photo.isEmpty)
                                        ? FurqanColors.emeraldBright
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
                                                  ? FurqanType.arabicFamily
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
                                              ? FurqanType.arabicFamily
                                              : null,
                                          color: textColor,
                                        ),
                                      ),
                                      Text(
                                        readingSince,
                                        style: TextStyle(
                                          fontSize: responsive.fontSize(12),
                                          fontFamily: isArabic
                                              ? FurqanType.arabicFamily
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
                                    label:
                                        (streak == 1
                                                ? 'settings_streak_day'
                                                : 'settings_streak_days')
                                            .tr(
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
                            child: AppearancePreferences(prefs: widget.prefs),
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
                      AppearancePreferences(prefs: widget.prefs),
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
                  gradient: const [FurqanColors.emerald, FurqanColors.emeraldBright],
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
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: subTextColor.withValues(alpha: 0.6),
                ),
              ),
            ),
            SizedBox(height: responsive.sp(120)),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsSection(
    bool isDark,
    Color cardColor,
    Color borderColor,
    Responsive responsive,
    Color subTextColor,
  ) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (_, state) =>
          state.error == 'prayer_alert_update_failed' ||
          state.error == 'challenge_alert_update_failed',
      listener: (context, state) =>
          SnackBarHelper.showSnackBarOnce(context, state.error!.tr()),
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
            settingsPanel(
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
                  _buildFajrAlarmRow(isDark),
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
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_notifications_challenge_updates'.tr(),
                    subtitle: 'settings_challenge_reminder_times'.tr(),
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFF8B5CF6),
                    value:
                        settingsState.preferences.dailyChallengesNotifications,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updatePreferences(dailyChallengesNotifications: v),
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
        settingsPanel(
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
              color: FurqanColors.emerald,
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

  Widget _buildFajrAlarmRow(bool isDark) {
    final isArabic = context.locale.languageCode == 'ar';
    const offsets = [0, 5, 10, 15, 30];
    return Column(
      children: [
        SwitchRow(
          label: isArabic ? 'منبّه صلاة الفجر' : 'Fajr Wake-Up Alarm',
          subtitle: isArabic
              ? 'تنبيه بصوت الأذان للاستيقاظ لصلاة الفجر'
              : 'Adhan wake-up alert scheduled before or at Fajr',
          icon: Icons.alarm_rounded,
          iconColor: FurqanColors.emeraldBright,
          value: _isFajrAlarmEnabled,
          onChanged: (v) => _updateFajrAlarm(enabled: v),
          isDark: isDark,
        ),
        if (_isFajrAlarmEnabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: offsets.map((mins) {
                final selected = _fajrAlarmOffsetMinutes == mins;
                final label = mins == 0
                    ? (isArabic ? 'عند الأذان' : 'At Fajr')
                    : (isArabic ? 'قبل $mins د' : '-${mins}m');
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  selectedColor: FurqanColors.emerald,
                  labelStyle: TextStyle(
                    fontSize: FurqanType.caption,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? Colors.white
                        : (isDark ? Colors.white70 : const Color(0xFF334155)),
                  ),
                  onSelected: (_) => _updateFajrAlarm(offsetMinutes: mins),
                );
              }).toList(),
            ),
          ),
      ],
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
          title: 'settings_quick_actions_add_widget'.tr().toUpperCase(),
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
      child: settingsPanel(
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
                borderRadius: BorderRadius.circular(FurqanRadius.md),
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
                borderRadius: BorderRadius.circular(FurqanRadius.md),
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
}
