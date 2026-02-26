import 'package:flutter/material.dart';

/// A custom page view that simulates realistic Quran/Mushaf page turning
/// with natural paper behavior, curvature, shadows, and respectful motion.
class MushafPageView extends StatefulWidget {
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final PageController controller;
  final ValueChanged<int>? onPageChanged;
  final Axis scrollDirection;

  const MushafPageView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.controller,
    this.onPageChanged,
    this.scrollDirection = Axis.horizontal,
  });

  @override
  State<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<MushafPageView> {
  double _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.controller.initialPage.toDouble();
    widget.controller.addListener(_onPageScroll);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPageScroll);
    super.dispose();
  }

  void _onPageScroll() {
    if (widget.controller.page != null) {
      setState(() {
        _currentPage = widget.controller.page!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification) {
          final page = widget.controller.page?.round() ?? 0;
          widget.onPageChanged?.call(page);
        }
        return false;
      },
      child: PageView.builder(
        controller: widget.controller,
        itemCount: widget.itemCount,
        scrollDirection: widget.scrollDirection,
        // Use custom physics for natural, calm page turning
        physics: const MushafPagePhysics(),
        itemBuilder: (context, index) {
          return _MushafPageTransition(
            currentPage: _currentPage,
            index: index,
            child: widget.itemBuilder(context, index),
          );
        },
      ),
    );
  }
}

/// Custom scroll physics for calm, respectful page turning
/// - Slower, more deliberate motion
/// - Natural deceleration (like real paper settling)
/// - No harsh snapping
class MushafPagePhysics extends ScrollPhysics {
  const MushafPagePhysics({super.parent});

  @override
  MushafPagePhysics applyTo(ScrollPhysics? ancestor) {
    return MushafPagePhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => const SpringDescription(
    mass: 100, // Heavier mass = slower, more deliberate motion
    stiffness: 80, // Lower stiffness = softer settling
    damping: 1.2, // Moderate damping = natural deceleration without bounce
  );

  @override
  double get minFlingVelocity => 200.0; // Requires more intentional swipe

  @override
  double get maxFlingVelocity => 1500.0; // Cap velocity for calm motion
}

/// Individual page transition with realistic paper effects
class _MushafPageTransition extends StatelessWidget {
  final double currentPage;
  final int index;
  final Widget child;

  const _MushafPageTransition({
    required this.currentPage,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate how far this page is from being the current page
    // -1 = one page to the left, 0 = current, 1 = one page to the right
    final double offset = currentPage - index;

    // Clamp for reasonable transformation range
    final double clampedOffset = offset.clamp(-1.5, 1.5);

    // === TRANSFORMS ===

    // 1. Rotation around the spine (Y-axis perspective rotation)
    // Maximum rotation angle (in radians) - ~25 degrees for subtle paper lift
    const double maxRotation = 0.4;
    final double rotation = clampedOffset * maxRotation;

    // 2. Scale - slight scale down when page is turning (paper appears to recede)
    final double scale = 1.0 - (clampedOffset.abs() * 0.08).clamp(0.0, 0.12);

    // 3. Horizontal translation for natural page separation
    final double screenWidth = MediaQuery.of(context).size.width;
    final double translation = clampedOffset * screenWidth * 0.15;

    // 4. Curvature near spine - pages curl slightly when turning
    // This creates the illusion of paper bending
    final double curveFactor = (1 - clampedOffset.abs()).clamp(0.0, 1.0);

    // 5. Shadow intensity based on page position
    final double shadowIntensity = (clampedOffset.abs() * 0.3).clamp(0.0, 0.25);

    // 6. Opacity - pages fade slightly as they turn away
    final double opacity = (1.0 - clampedOffset.abs() * 0.15).clamp(0.7, 1.0);

    // === BUILD TRANSFORMATION MATRIX ===
    final Matrix4 transform = Matrix4.identity()
      ..setEntry(3, 2, 0.001) // Perspective
      ..translate(translation)
      ..rotateY(rotation)
      ..scale(scale);

    return Transform(
      transform: transform,
      alignment: offset > 0
          ? Alignment
                .centerLeft // Right page rotates from left edge
          : Alignment.centerRight, // Left page rotates from right edge
      child: Opacity(
        opacity: opacity,
        child: Stack(
          children: [
            // The actual page content
            child,

            // Spine shadow overlay (simulates binding shadow)
            if (offset.abs() < 1.0)
              Positioned(
                left: offset > 0 ? 0 : null,
                right: offset <= 0 ? 0 : null,
                top: 0,
                bottom: 0,
                width: 40,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: offset > 0
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        end: offset > 0
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(
                            shadowIntensity * curveFactor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Page edge shadow (thickness illusion)
            if (offset.abs() > 0.1 && offset.abs() < 1.0)
              Positioned(
                left: offset > 0 ? null : 0,
                right: offset <= 0 ? null : 0,
                top: 0,
                bottom: 0,
                width: 3,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: offset > 0
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        end: offset > 0
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        colors: [
                          Colors.black.withOpacity(0.1 * curveFactor),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Alternative simpler page transition for less powerful devices
/// Uses only opacity and subtle translation
class SimpleMushafPageTransition extends StatelessWidget {
  final double currentPage;
  final int index;
  final Widget child;

  const SimpleMushafPageTransition({
    super.key,
    required this.currentPage,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final double offset = currentPage - index;
    final double clampedOffset = offset.clamp(-1.0, 1.0);

    // Simple fade and subtle scale
    final double opacity = (1.0 - clampedOffset.abs() * 0.3).clamp(0.5, 1.0);
    final double scale = 1.0 - (clampedOffset.abs() * 0.05).clamp(0.0, 0.08);

    return Opacity(
      opacity: opacity,
      child: Transform.scale(scale: scale, child: child),
    );
  }
}
