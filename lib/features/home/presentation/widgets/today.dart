import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/themes/theme_system.dart';

class Today extends StatelessWidget {
  const Today({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        border: Border.all(color: QuranAppTheme.gray200, width: 0.6),
      ),
      child: weekDays(context),
    );
  }
}

Widget weekDays(BuildContext context) {
  final now = DateTime.now();
  // Start of week (Sunday)
  final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
  final weekDates = List.generate(7, (index) {
    return startOfWeek.add(Duration(days: index));
  });

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: weekDates.map((date) {
        final isToday =
            date.day == now.day &&
            date.month == now.month &&
            date.year == now.year;

        // Format day name (e.g., Sun, Mon / أحد, إثنين)
        String dayName = DateFormat.E(context.locale.toString()).format(date);
        // For English, we might want shorter names like SU, M, T if space is tight,
        // but standard abbreviation is fine.

        return Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: isToday ? QuranAppTheme.green : Colors.transparent,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
          child: Center(
            child: Text(
              dayName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isToday ? QuranAppTheme.gray100 : QuranAppTheme.gray300,
                fontSize: 12, // Adjust font size if needed
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );
}
