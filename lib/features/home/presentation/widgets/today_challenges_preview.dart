import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class TodayChallengesPreview extends StatelessWidget {
  const TodayChallengesPreview({
    super.key,
    required this.textColor,
    required this.onNavigateToChallenges,
  });
  final Color textColor;
  final VoidCallback onNavigateToChallenges;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'home_todays_challenges'.tr(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        GestureDetector(
          onTap: onNavigateToChallenges,
          child: Text(
            'home_view_all'.tr(),
            style: const TextStyle(
              fontSize: FurqanType.caption,
              fontWeight: FontWeight.bold,
              color: FurqanColors.emeraldBright,
            ),
          ),
        ),
      ],
    );
  }
}
