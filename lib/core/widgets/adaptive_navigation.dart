import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:furqan/core/design/app_design_system.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/utils/constants_imgs.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/custom_container.dart';
import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_listen_page.dart';
import 'package:furqan/features/tafsir/domain/models/tafsir_models.dart';

/// Navigation tab data
class NavTabData {
  final String iconPath;
  final String labelKey;

  const NavTabData({required this.iconPath, required this.labelKey});
}

/// List of all navigation tabs (5 items)
const List<NavTabData> navTabs = [
  NavTabData(iconPath: ConstantsImgs.homeIcon, labelKey: 'navigation_home'),
  NavTabData(iconPath: ConstantsImgs.readingIcon, labelKey: 'quran_reading'),
  NavTabData(iconPath: ConstantsImgs.searchIcon, labelKey: 'common_search'),
  NavTabData(iconPath: ConstantsImgs.statsIcon, labelKey: 'navigation_stats'),
  NavTabData(
    iconPath: ConstantsImgs.settingsIcon,
    labelKey: 'navigation_settings',
  ),
];

/// Adaptive navigation that switches between bottom bar and side rail
class AdaptiveNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChanged;
  final Widget content;
  final Widget? miniPlayer;

  const AdaptiveNavigation({
    super.key,
    required this.currentIndex,
    required this.onTabChanged,
    required this.content,
    this.miniPlayer,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    // Use side rail for landscape OR tablet/desktop
    final useSideRail =
        responsive.isLandscape || responsive.isTablet || responsive.isDesktop;

    if (useSideRail) {
      return _SideRailLayout(
        currentIndex: currentIndex,
        onTabChanged: onTabChanged,
        content: content,
        miniPlayer: miniPlayer,
      );
    } else {
      return _BottomNavLayout(
        currentIndex: currentIndex,
        onTabChanged: onTabChanged,
        content: content,
        miniPlayer: miniPlayer,
      );
    }
  }
}

/// Portrait mode layout with bottom navigation
class _BottomNavLayout extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChanged;
  final Widget content;
  final Widget? miniPlayer;

  const _BottomNavLayout({
    required this.currentIndex,
    required this.onTabChanged,
    required this.content,
    this.miniPlayer,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Column(
        children: [
          // Mini player at top (portrait mode)
          if (miniPlayer != null) miniPlayer!,
          // Main content
          Expanded(child: content),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Transform.translate(
        offset: const Offset(0, 10),
        child: SizedBox(
          height: responsive.isLandscape ? 100 : 80,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: responsive.sp(12)),
            child: _GlassBottomNavBar(
              currentIndex: currentIndex,
              onTabChanged: onTabChanged,
            ),
          ),
        ),
      ),
    );
  }
}

/// Landscape/Tablet mode layout with side navigation rail
class _SideRailLayout extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChanged;
  final Widget content;
  final Widget? miniPlayer;

  const _SideRailLayout({
    required this.currentIndex,
    required this.onTabChanged,
    required this.content,
    this.miniPlayer,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        children: [
          // Left Navigation Rail
          _GlassSideRail(
            currentIndex: currentIndex,
            onTabChanged: onTabChanged,
          ),
          // Vertical divider
          Container(
            width: 0.5,
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.08),
          ),
          // Main content (takes remaining space - no mini player in landscape)
          Expanded(child: content),
        ],
      ),
    );
  }
}

/// Glass-style bottom navigation bar for portrait mode
class _GlassBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChanged;

  const _GlassBottomNavBar({
    required this.currentIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleCubit>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(responsive.radius(20)),
      child: CustomContainer(
        color: isDark ? const Color(0x33000000) : const Color(0xB3FFFFFF),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.sp(8),
            vertical: responsive.sp(8),
          ),
          child: Row(
            children: navTabs.asMap().entries.map((entry) {
              final index = entry.key;
              final tab = entry.value;
              final isActive = currentIndex == index;

              return Expanded(
                child: _BottomNavItem(
                  iconPath: tab.iconPath,
                  label: tab.labelKey.tr(),
                  isActive: isActive,
                  isDark: isDark,
                  onTap: () => onTabChanged(index),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Glass-style side navigation rail for landscape/tablet mode
/// Structure: Logo (top) -> Nav Items (expanded middle) -> Mini Player (bottom, if audio)
class _GlassSideRail extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChanged;

  const _GlassSideRail({
    required this.currentIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleCubit>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final audioState = context.watch<AudioCubit>().state;
    final hasAudio = audioState.hasAudio;

    // Wider to fit text for mini player
    const double railWidth = 72.0;

    return SafeArea(
      child: Container(
        width: railWidth,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.05),
                  width: 0.5,
                ),
              ),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top -
                        MediaQuery.of(context).padding.bottom -
                        16,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // TOP: App Logo (static, non-clickable) - compact
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: _buildLogo(),
                        ),
                        Divider(
                          height: 1,
                          indent: 6,
                          endIndent: 6,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.black.withValues(alpha: 0.05),
                        ),

                        // MIDDLE: Navigation Items (Expanded with spaceEvenly)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            mainAxisSize: MainAxisSize.max,
                            children: navTabs.asMap().entries.map((entry) {
                              final index = entry.key;
                              final tab = entry.value;
                              final isActive = currentIndex == index;

                              return _SideRailNavItem(
                                iconPath: tab.iconPath,
                                isActive: isActive,
                                isDark: isDark,
                                onTap: () => onTabChanged(index),
                              );
                            }).toList(),
                          ),
                        ),

                        // BOTTOM: Mini Player (only if audio is playing)
                        if (hasAudio) ...[
                          Divider(
                            height: 1,
                            indent: 6,
                            endIndent: 6,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.black.withValues(alpha: 0.05),
                          ),
                          _SideRailMiniPlayer(
                            audioState: audioState,
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom nav item
class _BottomNavItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.iconPath,
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final activeColor =
        QuranDesignSystem.components.bottomNavigation.activeColor;
    final inactiveColor =
        QuranDesignSystem.components.bottomNavigation.inactiveColor;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: responsive.sp(4)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
              height: responsive.iconSize(20),
              width: responsive.iconSize(20),
              colorFilter: ColorFilter.mode(
                isActive ? activeColor : inactiveColor,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(height: responsive.sp(2)),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: context.locale.languageCode == 'ar'
                    ? "IBM Plex Sans Arabic"
                    : "Ubuntu",
                fontSize: responsive.fontSize(9),
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? activeColor
                    : isDark
                    ? Colors.grey[400]
                    : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Side rail nav item (icon only) - compact for landscape
class _SideRailNavItem extends StatelessWidget {
  final String iconPath;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _SideRailNavItem({
    required this.iconPath,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor =
        QuranDesignSystem.components.bottomNavigation.activeColor;
    final inactiveColor =
        QuranDesignSystem.components.bottomNavigation.inactiveColor;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(color: activeColor.withValues(alpha: 0.3), width: 1)
              : null,
        ),
        child: Center(
          child: SvgPicture.asset(
            iconPath,
            height: 18,
            width: 18,
            colorFilter: ColorFilter.mode(
              isActive ? activeColor : inactiveColor,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

/// Expanded side rail mini player with surah info
class _SideRailMiniPlayer extends StatelessWidget {
  final AudioState audioState;
  final bool isDark;

  const _SideRailMiniPlayer({required this.audioState, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isPlaying = audioState.isPlaying;
    final surahNumber = audioState.currentSurahNumber;
    final surahName = audioState.currentSurahName;
    final reciterName = audioState.reciterName;

    return GestureDetector(
      onTap: () async {
        if (audioState.audioType == AudioType.quran) {
          // Fetch surah metadata to get revelationPlace and totalAyahs
          String revelationPlace = '';
          int totalAyahs = 0;
          
          try {
            final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
            final surahs = await getAllSurahMetaUseCase();
            
            if (audioState.currentSurahNumber > 0 && audioState.currentSurahNumber <= surahs.length) {
              final surahMeta = surahs[audioState.currentSurahNumber - 1];
              revelationPlace = surahMeta.place;
              totalAyahs = surahMeta.count;
            }
          } catch (e) {
            debugPrint('Error loading surah metadata: $e');
          }

          if (!context.mounted) return;
          
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => ListeningSessionScreen(
                surahNumber: audioState.currentSurahNumber,
                surahName: audioState.currentSurahName,
                surahNameArabic: audioState.currentSurahNameArabic,
                revelationPlace: revelationPlace,
                totalAyahs: totalAyahs,
              ),
            ),
            (route) => route.isFirst,
          );
        } else if (audioState.audioType == AudioType.tafsir) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => TafsirListenPage(
                audio: TafsirAudio(
                  id: 0,
                  tafsirId: 0,
                  name: audioState.tafsirTitle ?? '',
                  url: audioState.audioUrl ?? '',
                  suraId: audioState.currentSurahNumber,
                ),
                surahName: audioState.currentSurahName,
                surahNameArabic: audioState.currentSurahNameArabic,
                surahNumber: audioState.currentSurahNumber,
              ),
            ),
            (route) => route.isFirst,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Surah number badge
            if (surahNumber > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$surahNumber',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
      
            const SizedBox(height: 2),
      
            // Surah name (truncated)
            if (surahName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  surahName,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
      
            // Reciter name (truncated)
            if (reciterName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  reciterName,
                  style: TextStyle(
                    fontSize: 8,
                    color: isDark ? Colors.white60 : Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
      
            const SizedBox(height: 4),
      
            // Play/Pause button
            GestureDetector(
              onTap: () {
                final audioCubit = context.read<AudioCubit>();
                if (isPlaying) {
                  audioCubit.pause();
                } else {
                  audioCubit.play();
                }
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Stop button
            GestureDetector(
              onTap: () => context.read<AudioCubit>().stop(),
              child: Icon(
                Icons.close,
                color: isDark ? Colors.white54 : Colors.grey.shade600,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildLogo() {
  return Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF059669).withValues(alpha: 0.2),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        'assets/images/logo.jpg',
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback to app icon if logo fails to load
          return Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF10B981), Color(0xFF059669)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'ف',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
