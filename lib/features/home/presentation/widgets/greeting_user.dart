import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/home/presentation/widgets/user_img.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_state.dart';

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

    // Get first name (no transliteration needed since we have both languages stored)
    String firstName =
        widget.userName?.split(' ').first ?? widget.userName ?? '';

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
            const SizedBox(height: FurqanSpace.xs),
            Text(
              'home_blessing_subtitle'.tr(),
              style: TextStyle(fontSize: FurqanType.caption, color: widget.subTextColor),
            ),
          ],
        ),
        // Use BlocBuilder to auto-sync avatar when changed in settings
        BlocBuilder<SettingsCubit, SettingsState>(
          // Only rebuild when profile photo changes
          buildWhen: (previous, current) =>
              previous.profile?.profileImage != current.profile?.profileImage,
          builder: (context, settingsState) {
            // Prefer settings state photo, fallback to widget prop
            final currentPhoto =
                settingsState.profile?.profileImage ?? widget.userPhoto;

            return Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(FurqanSpace.xxs),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: FurqanColors.emeraldBright, width: 2),
              ),
              child: (currentPhoto == null || currentPhoto.isEmpty)
                  ? _buildHolderImg(widget.userName, context)
                  : _buildUserRealImg(currentPhoto),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHolderImg(String? userName, BuildContext context) {
    return UserImg(userName: userName, context: context);
  }

  Widget _buildUserRealImg(String? userPhoto) {
    final isLocalFile =
        userPhoto != null &&
        (userPhoto.startsWith('/') || userPhoto.startsWith('file://'));

    return CircleAvatar(
      radius: 20,
      backgroundImage: isLocalFile
          ? FileImage(File(userPhoto.replaceFirst('file://', '')))
                as ImageProvider
          : NetworkImage(userPhoto!),
    );
  }
}
