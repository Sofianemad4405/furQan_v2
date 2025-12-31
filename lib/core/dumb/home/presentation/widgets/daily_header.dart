import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class DailyHeader extends StatelessWidget {
  const DailyHeader({super.key, required this.isDark, required this.onBack});
  final bool isDark;
  final Function() onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.grey.shade300,
              ),
            ),
            child: Icon(
              Icons.arrow_back,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'home_daily_challenges'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            Text(
              'home_challenges_subtitle'.tr(),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey : Colors.grey[600],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
