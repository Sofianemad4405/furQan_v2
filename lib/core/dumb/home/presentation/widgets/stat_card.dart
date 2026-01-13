import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class StatCard extends StatefulWidget {
  const StatCard({
    super.key,
    required this.isDark,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });
  final bool isDark;
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: widget.isDark
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.color.withValues(alpha: 0.15),
                    widget.color.withValues(alpha: 0.05),
                    Colors.white.withValues(alpha: 0.05),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, widget.color.withValues(alpha: 0.05)],
                ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          boxShadow: widget.isDark
              ? []
              : [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.1),
                    blurRadius: 10,
                  ),
                ],
        ),
        child: Stack(
          children: [
            // Top Left Border
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: widget.isDark
                          ? Colors.white30
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                    left: BorderSide(
                      color: widget.isDark
                          ? Colors.white30
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                  ),
                ),
              ),
            ),
            // Bottom Right Border
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: widget.isDark
                          ? Colors.white30
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                    right: BorderSide(
                      color: widget.isDark
                          ? Colors.white30
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(12),
                  ),
                ),
              ),
            ),
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [widget.color, widget.color.withValues(alpha: 0.7)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, size: 14, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.value.localizedDigits(context),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: widget.isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    widget.label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? Colors.white38 : Colors.black38,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
