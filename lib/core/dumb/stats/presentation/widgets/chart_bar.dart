import 'package:flutter/material.dart';

class ChartBar extends StatelessWidget {
  final double heightFactor;
  final String label;
  final bool isActive;

  const ChartBar({
    super.key,
    required this.heightFactor,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 8,
            height: 140 * heightFactor, // Scale height
            decoration: BoxDecoration(
              gradient: isActive
                  ? const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFF34D399), Color(0xFF059669)], // Emerald
                    )
                  : const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFF475569), Color(0xFF334155)], // Slate
                    ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF34D399).withValues(alpha: 0.4),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF34D399) : Colors.blueGrey[500],
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
