import 'dart:async';

import 'package:flutter/material.dart';

/// Floating previous/next page buttons for one-handed Mushaf reading.
class OneHandedNavigationOverlay extends StatefulWidget {
  final PageController controller;
  final VoidCallback? onPageTapped;

  const OneHandedNavigationOverlay({
    super.key,
    required this.controller,
    this.onPageTapped,
  });

  @override
  State<OneHandedNavigationOverlay> createState() =>
      _OneHandedNavigationOverlayState();
}

class _OneHandedNavigationOverlayState
    extends State<OneHandedNavigationOverlay> {
  bool _showButtons = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _startHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    if (!_showButtons && mounted) {
      setState(() => _showButtons = true);
    }
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _showButtons) {
        setState(() => _showButtons = false);
      }
    });
  }

  void _nextPage() {
    widget.controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _prevPage() {
    widget.controller.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: (_) {
        _startHideTimer();
        widget.onPageTapped?.call();
      },
      onPanDown: (_) => _startHideTimer(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IgnorePointer(
            ignoring: !_showButtons,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _showButtons ? 1.0 : 0.0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FloatingNavBtn(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () {
                        _startHideTimer();
                        _prevPage();
                      },
                    ),
                    _FloatingNavBtn(
                      icon: Icons.arrow_forward_ios_rounded,
                      onTap: () {
                        _startHideTimer();
                        _nextPage();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _FloatingNavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.4),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: const Color(0xFF059669), size: 24),
        ),
      ),
    );
  }
}

// ════════════════════ Tile Action Icon Button ════════════════════════════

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
