// import 'dart:developer';

// import 'package:flutter/material.dart' hide AboutDialog;
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/di/get_it_service.dart';
// import 'package:furqan/core/services/prefs.dart';
// import 'package:furqan/core/themes/cubit/theme_cubit.dart';
// import 'package:furqan/core/dumb/home/presentation/cubit/user_progress_cubit.dart';
// import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
// import 'package:furqan/features/settings/data/models/quick_action.dart';
// import 'package:furqan/features/settings/presentation/screens/edit_profile_page.dart';
// import 'package:furqan/features/settings/presentation/widgets/app_version.dart';
// import 'package:furqan/features/settings/presentation/widgets/appearance_section.dart';
// import 'package:furqan/features/settings/presentation/widgets/audio_language_section.dart';
// import 'package:furqan/features/settings/presentation/widgets/dialogs/about.dart';
// import 'package:furqan/features/settings/presentation/widgets/dialogs/feedback.dart';
// import 'package:furqan/features/settings/presentation/widgets/dialogs/privacy.dart';
// import 'package:furqan/features/settings/presentation/widgets/dialogs/rate_app.dart';
// import 'package:furqan/features/settings/presentation/widgets/glass_card.dart';
// import 'package:furqan/features/settings/presentation/widgets/liked_ayahs_list.dart';
// import 'package:furqan/features/settings/presentation/widgets/notifications_section.dart';
// import 'package:furqan/features/settings/presentation/widgets/profile_card.dart';
// import 'package:furqan/features/settings/presentation/widgets/quick_actions.dart';
// import 'package:furqan/features/settings/presentation/widgets/settings_header.dart';
// import 'package:furqan/features/settings/presentation/widgets/taps.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:gap/gap.dart';
// import 'package:get/get.dart' hide Trans;
// import 'package:iconsax/iconsax.dart';
// import 'package:furqan/features/settings/presentation/cubit/settings_cubit.dart';
// import 'package:furqan/features/settings/presentation/cubit/settings_state.dart';
// import 'package:furqan/core/themes/cubit/locale_cubit.dart';

// class SettingsScreen extends StatefulWidget {
//   final VoidCallback? onLogout;

//   const SettingsScreen({super.key, this.onLogout});

//   @override
//   State<SettingsScreen> createState() => _SettingsScreenState();
// }

// class _SettingsScreenState extends State<SettingsScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   // Settings state (UI only)
//   String theme = 'light';
//   String fontSize = 'medium';
//   String arabicFont = 'amiri';
//   Map<String, String> availableLanguages = const {
//     'english': 'English',
//     'arabic': 'العربية (Arabic)',
//   };

//   String? userName;
//   String? userPhoto;
//   String? userEmail;
//   String? userBio;
//   Map<String, String> reciters = {};

//   Future<void> _getUserData() async {
//     final prefs = sl<Prefs>();
//     final name = prefs.name;
//     final photo = prefs.photo;
//     final email = prefs.email;
//     final bio = prefs.bio;

//     setState(() {
//       userName = name;
//       userPhoto = photo;
//       userEmail = email;
//       userBio = bio;
//     });
//   }

//   Future<void> getAvailableReciters() async {
//     try {
//       final reciters = await context
//           .read<ReadingCubit>()
//           .getAvailableReciters();
//       setState(() {
//         this.reciters = reciters;
//       });
//     } catch (e) {
//       log(e.toString());
//     }
//   }

//   Future<void> _refreshData() async {
//     await _getUserData();
//     await getAvailableReciters();
//     if (mounted) {
//       context.read<UserProgressCubit>().init();
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _getUserData();
//     getAvailableReciters();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   Future<void> _navigateToProfileEdit() async {
//     final state = context.read<UserProgressCubit>().state;
//     String? name = userName;
//     String? email = userEmail;
//     String? bio = userBio;
//     String? photo = userPhoto;
//     int streak = 0;
//     int hasanat = 0;
//     int surahs = 0;

//     if (state is UserProgressLoaded) {
//       // name = state.userProgress.userName ?? name;
//       // email = state.userProgress.email ?? email;
//       // bio = state.userProgress.bio;
//       // photo = state.userProgress.profileImage ?? photo;
//       streak = state.userProgress.currentStreak;
//       hasanat = state.userProgress.totalHassanat;
//       surahs = state.userProgress.surahsRead;
//     }

//     await Navigator.of(context).push(
//       GetPageRoute(
//         page: () => ProfileEditScreen(
//           initialName: name,
//           initialEmail: email,
//           initialBio: bio,
//           profileImageUrl: photo,
//           currentStreak: streak,
//           totalHasanat: hasanat,
//           completedSurahs: surahs,
//         ),
//       ),
//     );

//     // Refresh user data when returning from edit profile
//     await _getUserData();
//   }

//   /// Quick Actions Handlers
//   void _handleLikedAyahs() {
//     _tabController.animateTo(1);
//   }

//   void _handleFeedback() {
//     showDialog(context: context, builder: (context) => const FeedbackDialog());
//   }

//   void _handleRateApp() {
//     showDialog(context: context, builder: (context) => const RateAppDialog());
//   }

//   void _handlePrivacy() {
//     showDialog(context: context, builder: (context) => const PrivacyDialog());
//   }

//   void _handleAbout() {
//     showDialog(context: context, builder: (context) => const AboutAppDialog());
//   }

//   void _handleSignOut() {
//     showDialog(
//       context: context,
//       builder: (context) => SignOutDialog(onConfirm: widget.onLogout),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeCubit>().isDarkMood();

//     return SafeArea(
//       child: NestedScrollView(
//         headerSliverBuilder: (context, innerBoxIsScrolled) => [
//           SliverToBoxAdapter(
//             child: Column(
//               children: [
//                 _buildHeader(isDark),
//                 _buildTabs(isDark, _tabController),
//               ],
//             ),
//           ),
//         ],
//         body: TabBarView(
//           controller: _tabController,
//           children: [_buildGeneralTab(isDark), _buildLikedTab(isDark)],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(bool isDark) {
//     return SettingsHeader(isDark: isDark);
//   }

//   Widget _buildTabs(bool isDark, TabController tabController) {
//     return Taps(isDark: isDark, tabController: tabController);
//   }

//   Widget _buildGeneralTab(bool isDark) {
//     return RefreshIndicator(
//       onRefresh: _refreshData,
//       child: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           BlocBuilder<UserProgressCubit, UserProgresState>(
//             builder: (context, state) {
//               String? photo;
//               String? name;
//               int streak = 0;
//               int hasanat = 0;
//               String readingSince = 'Reading since 2024';

//               if (state is UserProgressLoaded) {
//                 // photo = state.userProgress.profileImage;
//                 // name = state.userProgress.name; // Assuming name is in UserProgress, if not use local or prefs
//                 streak = state.userProgress.currentStreak;
//                 hasanat = state.userProgress.totalHassanat;

//                 // Format the createdAt date
//                 // Format the createdAt date
//                 final createdAt = state.userProgress.createdAt;
//                 readingSince = 'settings_reading_since'.tr(
//                   namedArgs: {
//                     'date': DateFormat(
//                       'MMMM yyyy',
//                       context.locale.toString(),
//                     ).format(createdAt),
//                   },
//                 );
//               }

//               // Fallback to local state if not loaded or null (for name/photo if not in progress)
//               photo ??= userPhoto;
//               name ??= userName;

//               return ProfileCard(
//                 userPhoto: photo,
//                 navigateToProfileEdit: _navigateToProfileEdit,
//                 userName: name,
//                 currentStreak: streak,
//                 totalHasanat: hasanat,
//                 readingSince: readingSince,
//               );
//             },
//           ),

//           const Gap(16),
//           BlocBuilder<UserProgressCubit, UserProgresState>(
//             builder: (context, state) {
//               if (state is UserProgressLoaded) {
//                 return AppearanceSection(
//                   isDark: isDark,
//                   theme: context.read<ThemeCubit>().state == ThemeMode.dark
//                       ? 'dark'
//                       : 'light',
//                   fontSize: sl<Prefs>().fontSize,
//                   arabicFont: sl<Prefs>().arabicFont,
//                 );
//               } else if (state is UserProgressLoading) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               return const SizedBox.shrink();
//             },
//           ),
//           const Gap(16),
//           BlocBuilder<SettingsCubit, SettingsState>(
//             builder: (context, state) {
//               final currentLocale = context.watch<LocaleCubit>().state;
//               final languageCode = currentLocale.languageCode;
//               final displayLanguage = languageCode == 'ar'
//                   ? 'arabic'
//                   : 'english';

//               return AudioLanguageSection(
//                 isDark: isDark,
//                 selectedReciterId: state.selectedReciterId,
//                 reciters: reciters,
//                 availableLanguages: availableLanguages,
//                 onReciterChanged: (value) {
//                   context.read<SettingsCubit>().updateReciter(value);
//                 },
//                 onLanguageChanged: (value) {
//                   final code = value == 'arabic' ? 'ar' : 'en';
//                   context.read<LocaleCubit>().changeLocale(context, code);
//                 },
//                 onAutoPlayChanged: (value) {
//                   context.read<SettingsCubit>().toggleAutoPlay(value);
//                 },
//                 onShowTranslationChanged: (value) {
//                   context.read<SettingsCubit>().toggleShowTranslation(value);
//                 },
//                 language: displayLanguage,
//                 autoPlay: state.autoPlay,
//                 showTranslation: state.showTranslation,
//               );
//             },
//           ),
//           const Gap(16),
//           BlocBuilder<SettingsCubit, SettingsState>(
//             builder: (context, state) {
//               return NotificationsSection(
//                 isDark: isDark,
//                 notificationsPrayer: state.notificationsPrayer,
//                 notificationsReading: state.notificationsReading,
//                 notificationsChallenges: state.notificationsChallenges,
//                 onNotificationsPrayerChanged: (value) {
//                   context.read<SettingsCubit>().updateNotifications(
//                     prayer: value,
//                   );
//                 },
//                 onNotificationsReadingChanged: (value) {
//                   context.read<SettingsCubit>().updateNotifications(
//                     reading: value,
//                   );
//                 },
//                 onNotificationsChallengesChanged: (value) {
//                   context.read<SettingsCubit>().updateNotifications(
//                     challenges: value,
//                   );
//                 },
//               );
//             },
//           ),

//           const Gap(16),
//           _buildQuickActions(isDark),
//           const Gap(16),
//           _buildAppVersion(isDark),
//           const Gap(84),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickActions(bool isDark) {
//     final actions = [
//       QuickAction(
//         icon: Iconsax.heart5,
//         label: 'settings_quick_actions_liked_ayahs'.tr(),
//         color: Colors.pink,
//         onTap: _handleLikedAyahs,
//       ),
//       QuickAction(
//         icon: Iconsax.message,
//         label: 'settings_quick_actions_feedback'.tr(),
//         color: Colors.blue,
//         onTap: _handleFeedback,
//       ),
//       QuickAction(
//         icon: Iconsax.star5,
//         label: 'settings_quick_actions_rate_app'.tr(),
//         color: Colors.amber,
//         onTap: _handleRateApp,
//       ),
//       QuickAction(
//         icon: Iconsax.shield_security,
//         label: 'settings_quick_actions_privacy'.tr(),
//         color: Colors.green,
//         onTap: _handlePrivacy,
//       ),
//       QuickAction(
//         icon: Icons.info,
//         label: 'settings_quick_actions_about'.tr(),
//         color: Colors.purple,
//         onTap: _handleAbout,
//       ),
//       QuickAction(
//         icon: Iconsax.logout4,
//         label: 'settings_sign_out'.tr(),
//         color: Colors.grey,
//         onTap: _handleSignOut,
//       ),
//     ];

//     return QuickActions(isDark: isDark, actions: actions);
//   }

//   Widget _buildAppVersion(bool isDark) {
//     return AppVersion(isDark: isDark);
//   }

//   Widget _buildLikedTab(bool isDark) {
//     return RefreshIndicator(
//       onRefresh: _refreshData,
//       child: BlocBuilder<UserProgressCubit, UserProgresState>(
//         builder: (context, state) {
//           if (state is UserProgressLoaded) {
//             return ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 GlassCard(
//                   isDark: isDark,
//                   child: LikedAyahsList(
//                     likedAyahs: state.userProgress.likedAyahs,
//                   ),
//                 ),
//               ],
//             );
//           }
//           return ListView(
//             children: const [Center(child: CircularProgressIndicator())],
//           );
//         },
//       ),
//     );
//   }
// }
