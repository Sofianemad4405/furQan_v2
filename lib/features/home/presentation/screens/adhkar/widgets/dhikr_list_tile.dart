import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';
import 'package:furqan/features/home/presentation/screens/adhkar/widgets/custom_zikr_category_container.dart';

class DhikrListTile extends StatelessWidget {
  const DhikrListTile({
    super.key,
    required this.title,
    required this.count,
    this.onTap,
    required this.icon,
    required this.gradient,
  });
  final String title;
  final String icon;
  final int count;
  final Function()? onTap;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CustomContainer(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  height: 60,
                  width: 60,
                  child: CustomZikrCategoryContainer(
                    gradient: gradient,
                    iconPath: icon,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF3FB48B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Center(
                      child: Text(
                        "adhkar.itemsCount".tr(
                          namedArgs: {'count': count.toString()},
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: const Color(0xFF3FB48B)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
