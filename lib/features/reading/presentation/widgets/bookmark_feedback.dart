import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';

mixin BookmarkFeedback<T extends StatefulWidget> on State<T>, TickerProvider {
  OverlayEntry? _bookmarkOverlay;
  late AnimationController _bookmarkAnimationController;
  late Animation<double> _bookmarkScaleAnimation;
  late Animation<double> _bookmarkOpacityAnimation;

  @override
  void initState() {
    super.initState();
    _bookmarkAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bookmarkScaleAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 40),
          TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 30),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
        ]).animate(
          CurvedAnimation(
            parent: _bookmarkAnimationController,
            curve: Curves.easeInOut,
          ),
        );
    _bookmarkOpacityAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
        ]).animate(
          CurvedAnimation(
            parent: _bookmarkAnimationController,
            curve: Curves.easeInOut,
          ),
        );
  }

  @override
  void dispose() {
    _bookmarkAnimationController.dispose();
    _bookmarkOverlay?.remove();
    super.dispose();
  }

  void showBookmarkAnimation() {
    _bookmarkOverlay?.remove();
    _bookmarkOverlay = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: Center(
            child: AnimatedBuilder(
              animation: _bookmarkAnimationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _bookmarkScaleAnimation.value,
                  child: Opacity(
                    opacity: _bookmarkOpacityAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(FurqanSpace.xl),
                      decoration: BoxDecoration(
                        color: FurqanColors.emerald.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.bookmark_rounded,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_bookmarkOverlay!);
    _bookmarkAnimationController.forward(from: 0).then((_) {
      _bookmarkOverlay?.remove();
      _bookmarkOverlay = null;
    });
  }
}
