import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/home/presentation/models/dua_model.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';

class DuaCard extends StatelessWidget {
  final Dua dua;
  final bool isRecited;
  final VoidCallback onRecite;
  final IconData Function(DuaCategory) getCategoryIcon;
  final Color Function(DuaCategory) getCategoryColor;
  final String Function(DuaCategory) getCategoryName;
  final bool isDark;

  const DuaCard({
    super.key,
    required this.dua,
    required this.isRecited,
    required this.onRecite,
    required this.getCategoryIcon,
    required this.getCategoryColor,
    required this.getCategoryName,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? EmeraldColors.emerald900
                            : EmeraldColors.emerald100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        getCategoryIcon(dua.category),
                        color: isDark
                            ? EmeraldColors.emerald400
                            : EmeraldColors.emerald600,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dua.title.tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.grey.shade900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: getCategoryColor(
                              dua.category,
                            ).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            getCategoryName(dua.category),
                            style: TextStyle(
                              fontSize: 10,
                              color: getCategoryColor(dua.category),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'duaas_reward'.tr(),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      'duaas_hasanat_reward'.tr(
                        namedArgs: {'reward': dua.reward.toString()},
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? EmeraldColors.emerald400
                            : EmeraldColors.emerald600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Arabic Text
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? EmeraldColors.emerald900.withValues(alpha: 0.2)
                    : EmeraldColors.emerald50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                dua.arabic,
                style: TextStyle(
                  fontSize: 20,
                  height: 1.8,
                  color: isDark ? Colors.white : Colors.grey.shade900,
                  fontFamily: 'Amiri', // You'll need to add an Arabic font
                ),
                textDirection: ui.TextDirection.rtl,
              ),
            ),
            const SizedBox(height: 12),

            // Transliteration
            if (context.locale.languageCode != 'ar') ...[
              Text(
                dua.transliteration,
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Translation
            Text(
              dua.translation,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 16),

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isRecited ? null : onRecite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isRecited
                      ? (isDark
                            ? Colors.green[900]!.withValues(alpha: 0.3)
                            : Colors.green[100])
                      : EmeraldColors.emerald,
                  foregroundColor: isRecited
                      ? (isDark ? Colors.green[400] : Colors.green[700])
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: isRecited ? 0 : 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isRecited ? Icons.check_circle : Icons.favorite,
                      size: 20,
                      color: isRecited
                          ? (isDark ? Colors.green[400] : Colors.green[700])
                          : Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isRecited
                          ? 'duaas_mark_as_unrecited'.tr()
                          : 'duaas_mark_as_recited'.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: isRecited
                            ? (isDark ? Colors.green[400] : Colors.green[700])
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
