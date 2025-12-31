import 'package:flutter/material.dart';

class LikedTab extends StatefulWidget {
  const LikedTab({
    super.key,
    required this.likedAyahs,
    required this.isDark,
    required this.textColor,
    required this.subTextColor,
    required this.cardColor,
    required this.borderColor,
    required this.onDelete,
    required this.onToggleExpanded,
  });

  final List<Map<String, dynamic>> likedAyahs;
  final bool isDark;
  final Color textColor;
  final Color subTextColor;
  final Color cardColor;
  final Color borderColor;
  final Function(Map<String, dynamic>) onDelete;
  final Function(Map<String, dynamic>) onToggleExpanded;

  @override
  State<LikedTab> createState() => _LikedTabState();
}

class _LikedTabState extends State<LikedTab> {
  @override
  Widget build(BuildContext context) {
    if (widget.likedAyahs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 48,
                color: widget.subTextColor,
              ),
              const SizedBox(height: 16),
              Text(
                "No Liked Ayahs",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor,
                ),
              ),
              Text(
                "Ayahs you like will appear here.",
                style: TextStyle(fontSize: 12, color: widget.subTextColor),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      key: const ValueKey('liked'),
      children: widget.likedAyahs.map((ayah) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: widget.borderColor),
          ),
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${ayah['surah']} • ${ayah['ayah']}",
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => widget.onDelete(ayah),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: widget.subTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                ayah['text'],
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  height: 1.8,
                  color: widget.textColor,
                ),
              ),
              const SizedBox(height: 16),
              if (ayah['expanded']) ...[
                Divider(color: widget.borderColor),
                const SizedBox(height: 8),
                Text(
                  ayah['trans'],
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.subTextColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              GestureDetector(
                onTap: () => widget.onToggleExpanded(ayah),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ayah['expanded']
                            ? "Hide Translation"
                            : "Show Translation",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: widget.subTextColor,
                        ),
                      ),
                      Icon(
                        ayah['expanded']
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: widget.subTextColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
