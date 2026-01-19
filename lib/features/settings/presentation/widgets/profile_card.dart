import 'dart:developer';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/settings/presentation/widgets/profile_badge.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.userPhoto,
    required this.navigateToProfileEdit,
    required this.userName,
    required this.currentStreak,
    required this.totalAyahsRead,
    required this.readingSince,
  });
  final String? userPhoto;
  final Function()? navigateToProfileEdit;
  final String? userName;
  final int currentStreak;
  final int totalAyahsRead;
  final String readingSince;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF0D9488)],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: navigateToProfileEdit,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 3,
                    ),
                    image: (userPhoto != null && userPhoto!.isNotEmpty)
                        ? DecorationImage(
                            image: userPhoto!.startsWith('http')
                                ? NetworkImage(userPhoto!)
                                : FileImage(_getFile(userPhoto!))
                                      as ImageProvider,
                            fit: BoxFit.cover,
                            onError: (exception, stackTrace) {
                              log("Error loading profile image: $exception");
                            },
                          )
                        : const DecorationImage(
                            image: AssetImage("assets/imgs/user_not_found.jpg"),
                            fit: BoxFit.cover,
                          ),
                  ),
                  child: userPhoto == null
                      ? Center(
                          child: Text(
                            userName?.isNotEmpty == true
                                ? userName![0].toUpperCase()
                                : 'U',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (userName != null)
                        Text(
                          userName!,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
                                : null,
                            color: Colors.white,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        readingSince,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: const Color(0xFFD1FAE5),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ProfileBadge(
                            text: 'settings_streak_days'.tr(
                              namedArgs: {
                                'count': localizeNumber(currentStreak, context),
                              },
                            ),
                          ),
                          ProfileBadge(
                            text: 'settings_ayahs_count'.tr(
                              namedArgs: {
                                'count': localizeNumber(totalAyahsRead, context),
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  File _getFile(String path) {
    try {
      if (path.startsWith('file://')) {
        return File(Uri.parse(path).toFilePath());
      }
      return File(path);
    } catch (e) {
      log('Error parsing file path: $path, error: $e');
      return File(path);
    }
  }
}
