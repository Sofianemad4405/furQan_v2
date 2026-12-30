import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart'; // Added
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plan.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_landing_screen.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_setup_screen.dart';

/// Home card widget for the Khatmah Journey.
/// Shows circular progress, day counter, pages remaining, and continue button.
class KhatmahHomeCard extends StatelessWidget {
  final bool isDark;
  const KhatmahHomeCard({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KhatmahCubit, KhatmahState>(
      builder: (context, state) {
        if (state is KhatmahActive) {
          return _ActiveCard(plan: state.plan, isDark: isDark);
        }
        // No plan or completed — show invite card
        return _InviteCard(isDark: isDark);
      },
    );
  }
}

/// Card shown when an active plan exists.
class _ActiveCard extends StatelessWidget {
  final KhatmahPlan plan;
  final bool isDark;

  const _ActiveCard({required this.plan, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : FurqanColors.night;
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape =
        MediaQuery.of(context).size.width > MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: () => _navigateToKhatmah(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: EdgeInsets.all(isLandscape ? 16 : 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [FurqanColors.emeraldDeep, FurqanColors.night]
                : [EmeraldColors.emerald500, EmeraldColors.emerald700],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          boxShadow: [
            BoxShadow(
              color: EmeraldColors.emerald700.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: isLandscape
            ? _buildLandscapeContent(context, textColor, isArabic)
            : _buildPortraitContent(context, textColor, isArabic),
      ),
    );
  }

  Widget _buildPortraitContent(
    BuildContext context,
    Color textColor,
    bool isArabic,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            const Icon(
              FlutterIslamicIcons.quran2, // Updated
              color: Colors.white70,
              size: 20,
            ),
            const SizedBox(width: FurqanSpace.sm),
            Expanded(
              child: Text(
                'khatmah_journey_title'.tr(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: FurqanSpace.lg),

        // Middle: progress ring + info
        Row(
          children: [
            // Circular progress
            _buildMiniProgressRing(context),
            const SizedBox(width: FurqanSpace.lg),
            // Text info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'khatmah_day_of'.tr(
                      namedArgs: {
                        'current': localizeNumber(plan.currentDay, context),
                        'total': localizeNumber(plan.totalDays, context),
                      },
                    ),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xs),
                  const SizedBox(height: FurqanSpace.xs),
                  Text(
                    plan.isJuzBased
                        ? isArabic
                              ? 'المتبقي: ${localizeNumber((30 - KhatmahPlan.getJuzFromPage(plan.currentPage) + 1).clamp(0, 30), context)} جزء'
                              : 'Remaining: ${localizeNumber((30 - KhatmahPlan.getJuzFromPage(plan.currentPage) + 1).clamp(0, 30), context)} Juz'
                        : 'khatmah_remaining_pages'.tr(
                            namedArgs: {
                              'count': localizeNumber(
                                plan.pagesRemaining,
                                context,
                              ),
                            },
                          ),
                    style: TextStyle(
                      fontSize: FurqanType.label,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xs),
                  Text(
                    plan.isJuzBased
                        ? (KhatmahPlan.getJuzFromPage(plan.todayStartPage) ==
                                  KhatmahPlan.getJuzFromPage(plan.todayEndPage))
                              ? isArabic
                                    ? 'الجزء: ${localizeNumber(KhatmahPlan.getJuzFromPage(plan.todayStartPage), context)}'
                                    : 'Juz: ${localizeNumber(KhatmahPlan.getJuzFromPage(plan.todayStartPage), context)}'
                              : isArabic
                              ? 'الأجزاء: ${localizeNumber(KhatmahPlan.getJuzFromPage(plan.todayStartPage), context)} - ${localizeNumber(KhatmahPlan.getJuzFromPage(plan.todayEndPage), context)}'
                              : 'Juz: ${localizeNumber(KhatmahPlan.getJuzFromPage(plan.todayStartPage), context)} - ${localizeNumber(KhatmahPlan.getJuzFromPage(plan.todayEndPage), context)}'
                        : 'khatmah_pages_range'.tr(
                            namedArgs: {
                              'start': localizeNumber(
                                plan.todayStartPage,
                                context,
                              ),
                              'end': localizeNumber(plan.todayEndPage, context),
                            },
                          ),
                    style: TextStyle(
                      fontSize: FurqanType.caption,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: FurqanSpace.lg),

        // Continue button
        SizedBox(
          width: double.infinity,
          height: 42,
          child: ElevatedButton(
            onPressed: () => _navigateToKhatmah(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: EmeraldColors.emerald700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.md),
              ),
              elevation: 0,
            ),
            child: Text(
              'khatmah_continue_reading'.tr(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                fontFamily: FurqanType.arabicFamily,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeContent(
    BuildContext context,
    Color textColor,
    bool isArabic,
  ) {
    return Row(
      children: [
        _buildMiniProgressRing(context),
        const SizedBox(width: FurqanSpace.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'khatmah_journey_title'.tr(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                ),
              ),
              const SizedBox(height: FurqanSpace.xs),
              Text(
                'khatmah_day_of'.tr(
                  namedArgs: {
                    'current': localizeNumber(plan.currentDay, context),
                    'total': localizeNumber(plan.totalDays, context),
                  },
                ),
                style: const TextStyle(
                  fontSize: FurqanType.body,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                plan.isJuzBased
                    ? isArabic
                          ? 'المتبقي: ${localizeNumber((30 - KhatmahPlan.getJuzFromPage(plan.currentPage) + 1).clamp(0, 30), context)} جزء'
                          : 'Remaining: ${localizeNumber((30 - KhatmahPlan.getJuzFromPage(plan.currentPage) + 1).clamp(0, 30), context)} Juz'
                    : 'khatmah_remaining_pages'.tr(
                        namedArgs: {
                          'count': localizeNumber(plan.pagesRemaining, context),
                        },
                      ),
                style: TextStyle(
                  fontSize: FurqanType.caption,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: FurqanSpace.sm),
        ElevatedButton(
          onPressed: () => _navigateToKhatmah(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: EmeraldColors.emerald700,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            elevation: 0,
          ),
          child: Text(
            'khatmah_continue_reading'.tr(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: FurqanType.caption,
              fontFamily: FurqanType.arabicFamily,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniProgressRing(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: plan.progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 5,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                );
              },
            ),
          ),
          Text(
            '${localizeNumber((plan.progress * 100).toInt(), context)}%',
            style: const TextStyle(
              fontSize: FurqanType.label,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToKhatmah(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<KhatmahCubit>(),
          child: const KhatmahLandingScreen(),
        ),
      ),
    );
  }
}

/// Card shown when no active plan exists — invites user to start.
class _InviteCard extends StatelessWidget {
  final bool isDark;
  const _InviteCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: () => _navigateToSetup(context),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [FurqanColors.nightRaised, FurqanColors.night]
                : [const Color(0xFFECFDF5), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: EmeraldColors.emerald500.withValues(
              alpha: isDark ? 0.3 : 0.2,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: EmeraldColors.emerald500.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                FlutterIslamicIcons.quran2, // Updated
                color: EmeraldColors.emerald500,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'khatmah_journey_title'.tr(),
                    style: TextStyle(
                      fontSize: FurqanType.body,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : FurqanColors.night,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xxs),
                  Text(
                    'khatmah_invite_subtitle'.tr(),
                    style: TextStyle(
                      fontSize: FurqanType.caption,
                      color: isDark
                          ? Colors.blueGrey[300]
                          : Colors.blueGrey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: EmeraldColors.emerald500,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSetup(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<KhatmahCubit>(),
          child: const KhatmahSetupScreen(),
        ),
      ),
    );
  }
}
