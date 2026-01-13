import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';
import 'package:gap/gap.dart';

class DuasHeader extends StatelessWidget {
  final int totalDuasRecited;
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final bool isDark;

  const DuasHeader({
    super.key,
    required this.totalDuasRecited,
    required this.searchController,
    required this.onSearchChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.3)
            : Colors.white.withValues(alpha: 0.8),
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : EmeraldColors.emerald100,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: isDark
                            ? EmeraldColors.emerald900
                            : EmeraldColors.emerald100,
                        foregroundColor: isDark
                            ? EmeraldColors.emerald400
                            : EmeraldColors.emerald600,
                      ),
                    ),
                    const Gap(4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'duaas_title'.tr(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.grey.shade900,
                          ),
                        ),
                        Text(
                          'duaas_description'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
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
                      'duaas_recited_today'.tr(),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '$totalDuasRecited',
                      style: TextStyle(
                        fontSize: 18,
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
            const Gap(16),
            // Search Bar
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'duaas_search'.tr(),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark
                        ? Colors.grey.shade600
                        : EmeraldColors.emerald200,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark
                        ? Colors.grey.shade600
                        : EmeraldColors.emerald200,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
