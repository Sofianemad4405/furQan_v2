import 'package:flutter/material.dart';

class MushafTileIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const MushafTileIconButton({
    super.key,
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

// ════════════════════ Highlight Verse Model ═══════════════════════════════

/// Lightweight model replacing qcf_quran_lite's HighlightVerse.
class MushafHighlightVerse {
  final int surah;
  final int verseNumber;
  final int page;
  final Color color;

  const MushafHighlightVerse({
    required this.surah,
    required this.verseNumber,
    required this.page,
    required this.color,
  });
}
