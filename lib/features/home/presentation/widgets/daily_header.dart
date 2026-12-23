import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/app_back_button.dart';

class DailyHeader extends StatelessWidget {
  const DailyHeader({
    super.key,
    required this.isDark,
    required this.onBack,
    this.compact = false,
  });
  final bool isDark;
  final Function() onBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppBackButton(
          onPressed: onBack,
          color: isDark ? Colors.white : Colors.black,
          size: compact ? 18 : 22,
        ),
        SizedBox(width: compact ? 8 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'home_daily_challenges'.tr(),
                style: TextStyle(
                  fontSize: compact ? 16 : 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              if (!compact)
                Text(
                  'home_challenges_subtitle'.tr(),
                  style: TextStyle(
                    fontSize: FurqanType.caption,
                    color: isDark ? Colors.grey : Colors.grey[600],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
