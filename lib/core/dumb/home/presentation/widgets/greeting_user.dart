import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/home/presentation/widgets/user_img.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class GreetingUser extends StatefulWidget {
  const GreetingUser({
    super.key,
    this.userName,
    required this.userPhoto,
    required this.textColor,
    required this.subTextColor,
  });
  final String? userName;
  final String? userPhoto;
  final Color? textColor;
  final Color? subTextColor;

  @override
  State<GreetingUser> createState() => _GreetingUserState();
}

class _GreetingUserState extends State<GreetingUser> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    // Get first name and optionally transliterate for Arabic
    String firstName =
        widget.userName?.split(' ').first ?? widget.userName ?? '';
    if (isArabic && firstName.isNotEmpty) {
      // Only transliterate if the name appears to be in English (has latin chars)
      final hasLatinChars = RegExp(r'[a-zA-Z]').hasMatch(firstName);
      if (hasLatinChars) {
        firstName = transliterateToArabic(firstName.toLowerCase());
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width * .7),
              child: Text(
                'home_greeting_with_name'.tr(namedArgs: {'name': firstName}),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'home_blessing_subtitle'.tr(),
              style: TextStyle(fontSize: 12, color: widget.subTextColor),
            ),
          ],
        ),
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF10B981), width: 2),
          ),
          child: (widget.userPhoto == null || widget.userPhoto!.isEmpty)
              ? _buildHolderImg(widget.userName, context)
              : _buildUserRealImg(widget.userPhoto),
        ),
      ],
    );
  }

  Widget _buildHolderImg(String? userName, BuildContext context) {
    return UserImg(userName: userName, context: context);
  }

  Widget _buildUserRealImg(String? userPhoto) {
    return CircleAvatar(radius: 20, backgroundImage: NetworkImage(userPhoto!));
  }
}
