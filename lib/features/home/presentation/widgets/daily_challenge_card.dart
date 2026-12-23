import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'package:furqan/features/home/domain/entities/daily_challenge_view.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class DailyChallengeCard extends StatefulWidget {
  const DailyChallengeCard({
    super.key,
    required this.isCompleted,
    required this.isDark,
    required this.gradientColors,
    required this.challenge,
    required this.onAddOne,
    required this.onComplete,
  });
  final bool isCompleted;
  final bool isDark;
  final List<Color> gradientColors;
  final DailyChallengeView challenge;
  final Function() onAddOne;
  final Function() onComplete;

  @override
  State<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard> {
  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleCubit>().isArabic;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.isCompleted
            ? (widget.isDark
                  ? FurqanColors.emeraldDeep.withValues(alpha: 0.3)
                  : const Color(0xFFECFDF5))
            : (widget.isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white),
        borderRadius: BorderRadius.circular(FurqanRadius.xl),
        border: Border.all(
          color: widget.isCompleted
              ? FurqanColors.emeraldBright
              : (widget.isDark ? Colors.white10 : Colors.grey.shade200),
        ),
      ),
      child: Column(
        children: [
          // Icon & Text
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: widget.gradientColors),
                  borderRadius: BorderRadius.circular(FurqanRadius.lg),
                  boxShadow: [
                    BoxShadow(
                      color: widget.gradientColors[0].withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    getChallengeIcon(widget.challenge.meta.icon).icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: FurqanSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.challenge.meta.localizedTitle(isArabic),
                      style: TextStyle(
                        fontFamily: FurqanType.arabicFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : Colors.black,
                        decoration: widget.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      widget.challenge.meta.localizedDescription(isArabic),
                      style: TextStyle(
                        fontFamily: FurqanType.arabicFamily,
                        fontSize: FurqanType.caption,
                        color: widget.isDark ? Colors.grey : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'home_challenge_progress'.tr(),
                style: TextStyle(
                  fontFamily: FurqanType.arabicFamily,
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark ? Colors.grey : Colors.grey[600],
                ),
              ),
              Text(
                'home_challenge_progress_format'.tr(
                  namedArgs: {
                    'current': localizeNumber(
                      widget.challenge.progress.progress,
                      context,
                    ),
                    'target': localizeNumber(
                      widget.challenge.meta.target,
                      context,
                    ),
                  },
                ),
                style: TextStyle(
                  fontFamily: FurqanType.arabicFamily,
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: FurqanSpace.sm),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            tween: Tween<double>(
              begin: 0.0,
              end:
                  (widget.challenge.progress.target > 0
                          ? widget.challenge.progress.progress /
                                widget.challenge.progress.target
                          : 0.0)
                      .clamp(0.0, 1.0),
            ),
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(FurqanRadius.sm),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: widget.isDark
                      ? Colors.black26
                      : Colors.grey.shade100,
                  valueColor: AlwaysStoppedAnimation(widget.gradientColors[0]),
                ),
              );
            },
          ),

          // Actions
          if (!widget.isCompleted) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onAddOne,
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(
                      'home_challenge_add_one'.tr(),
                      style: const TextStyle(
                        fontFamily: FurqanType.arabicFamily,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.grey.shade100,
                      foregroundColor: widget.isDark
                          ? Colors.white
                          : Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FurqanRadius.md),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: FurqanSpace.md),
                ElevatedButton(
                  onPressed: widget.onComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF10B981,
                    ).withValues(alpha: 0.2),
                    foregroundColor: FurqanColors.emeraldBright,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                    ),
                  ),
                  child: Text(
                    'home_challenge_complete'.tr(),
                    style: const TextStyle(fontFamily: FurqanType.arabicFamily),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: FurqanSpace.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: FurqanColors.emeraldBright.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(FurqanRadius.md),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 16,
                    color: FurqanColors.emeraldBright,
                  ),
                  const SizedBox(width: FurqanSpace.sm),
                  Text(
                    'home_challenge_completed'.tr(),
                    style: const TextStyle(
                      fontFamily: FurqanType.arabicFamily,
                      fontWeight: FontWeight.bold,
                      fontSize: FurqanType.caption,
                      color: FurqanColors.emeraldBright,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
