import 'package:flutter/material.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/stat_card.dart';

class StatsCardsRow extends StatelessWidget {
  const StatsCardsRow({
    super.key,
    required this.isDark,
    required this.context,
    required this.values,
  });
  final bool isDark;
  final BuildContext context;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Row(children: statsCards(isDark, context, values));
  }
}

List<Widget> statsCards(
  bool isDark,
  BuildContext context,
  List<String> values,
) => [
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: "Hasanat",
      value: values[0],
      icon: Icons.star_rounded,
      color: Colors.amber,
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: "Surahs",
      value: values[1],
      icon: Icons.menu_book_rounded,
      color: Colors.blue,
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: "Minutes",
      value: values[2],
      icon: Icons.access_time_filled_rounded,
      color: const Color(0xFF10B981),
    ),
  ),
];
