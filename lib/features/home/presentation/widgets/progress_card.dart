import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class ProgressCard extends StatefulWidget {
  const ProgressCard({
    super.key,
    required this.isAllCompleted,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
    required this.isDark,
    required this.scaleAnimation,
  });
  final bool isAllCompleted;
  final int completedCount;
  final int totalCount;
  final double progress;
  final bool isDark;
  final Animation<double> scaleAnimation;
  @override
  State<ProgressCard> createState() => _ProgressCardState();
}

class _ProgressCardState extends State<ProgressCard> {
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(FurqanSpace.xl),
      decoration: BoxDecoration(
        gradient: widget.isAllCompleted
            ? const LinearGradient(
                colors: [FurqanColors.emerald, FurqanColors.emeraldDeep],
              )
            : (widget.isDark
                  ? const LinearGradient(
                      colors: [Color(0xFF312E81), FurqanColors.night],
                    )
                  : const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF2563EB)],
                    )),
        borderRadius: BorderRadius.circular(FurqanRadius.xl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isAllCompleted
                          ? 'home_all_goals_achieved'.tr()
                          : 'home_daily_progress'.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'home_challenge_progress_format'.tr(
                          namedArgs: {
                            'current': localizeNumber(
                              widget.completedCount,
                              context,
                            ),
                            'target': localizeNumber(
                              widget.totalCount,
                              context,
                            ),
                          },
                        ),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FurqanSpace.md),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: widget.isAllCompleted
                    ? ScaleTransition(
                        scale: widget.scaleAnimation,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.track_changes,
                              color: Colors.white,
                              size: 36,
                            ),
                            Transform.translate(
                              offset: const Offset(4, -4),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 16,
                              ),
                            ), // Mock arrow hitting
                          ],
                        ),
                      )
                    : const Icon(
                        Icons.track_changes,
                        color: Colors.white,
                        size: 32,
                      ),
              ),
            ],
          ),
          const SizedBox(height: FurqanSpace.lg),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            tween: Tween<double>(begin: 0, end: widget.progress),
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(FurqanRadius.sm),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.black26,
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
