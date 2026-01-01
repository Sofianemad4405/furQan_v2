import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class StreakCard extends StatefulWidget {
  const StreakCard({super.key, required this.isDark, required this.streak});
  final bool isDark;
  final int streak;

  @override
  State<StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<StreakCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDark
              ? [
                  const Color(0xFF7C2D12).withOpacity(0.6),
                  const Color(0xFF451A03).withOpacity(0.6),
                ]
              : [const Color(0xFFFFF7ED), const Color(0xFFFFEDD5)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Stack(
        children: [
          // Large transparent fire icon in top right
          Positioned(
            right: -30,
            top: -10,
            child: Icon(
              Icons.local_fire_department_rounded,
              size: 100,
              color: Colors.orange.withOpacity(0.1),
            ),
          ),
          // Content
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'home_your_streak'.tr(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'home_days'.tr(
                        namedArgs: {
                          'count': localizeNumber(widget.streak, context),
                        },
                      ),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark
                            ? Colors.white
                            : const Color(0xFF431407),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'home_streak_message'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark
                            ? Colors.orange[100]
                            : Colors.orange[800],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.orange, width: 2),
                  color: Colors.white.withOpacity(0.1),
                ),
                alignment: Alignment.center,
                child: Text(
                  'home_streak_bonus'.tr(
                    namedArgs: {'count': localizeNumber(50, context)},
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
