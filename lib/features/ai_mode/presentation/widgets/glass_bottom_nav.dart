import 'package:flutter/material.dart';
import '../theme/ai_mode_theme.dart';

class GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final Color activeColor;
  final bool isShown;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.activeColor,
    required this.isShown,
  });

  @override
  Widget build(BuildContext context) {
    return isShown
        ? Container(
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AiModeTheme.bgDark.withOpacity(0.8),
                  AiModeTheme.bgDark,
                ],
              ),
              border: const Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.menu_book,
                  label: "Quran",
                  isActive: currentIndex == 0,
                  onTap: () => onTap(0),
                  color: activeColor,
                ),
                // Center FAB-like button
                GestureDetector(
                  onTap: () => onTap(1),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.grey.shade800, Colors.grey.shade900],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.mic,
                      color: currentIndex == 1 ? activeColor : Colors.white,
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.chat_bubble_outline,
                  label: "AI Guide",
                  isActive: currentIndex == 2,
                  onTap: () => onTap(2),
                  color: activeColor,
                ),
              ],
            ),
          )
        : Container();
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color color;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? color : Colors.grey, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? color : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
