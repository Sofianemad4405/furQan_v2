import 'package:flutter/material.dart';

class ChartBar extends StatelessWidget {
  final double heightFactor;
  final String label;
  final bool isActive;
  final bool isEmpty; // When true, show faded bar indicating no data

  const ChartBar({
    super.key,
    required this.heightFactor,
    required this.label,
    required this.isActive,
    this.isEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    // Use minimum height of 0.05 when empty to show a small bar
    final effectiveHeight = isEmpty
        ? 0.05
        : (heightFactor < 0.05 && heightFactor > 0 ? 0.05 : heightFactor);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 8,
            height: 140 * effectiveHeight, // Scale height
            decoration: BoxDecoration(
              gradient: isEmpty
                  ? LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.grey.shade600.withValues(alpha: 0.3),
                        Colors.grey.shade400.withValues(alpha: 0.2),
                      ],
                    )
                  : isActive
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
              boxShadow: isActive && !isEmpty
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
            color: isEmpty
                ? Colors.grey.shade500
                : isActive
                ? const Color(0xFF34D399)
                : Colors.blueGrey[500],
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
