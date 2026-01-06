import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ProfileBadge extends StatelessWidget {
  const ProfileBadge({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontFamily: context.locale.languageCode == 'ar'
              ? 'IBM Plex Sans Arabic'
              : null,
        ),
      ),
    );
  }
}
