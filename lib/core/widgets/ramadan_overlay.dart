import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

class RamadanOverlay extends StatelessWidget {
  final Widget? child;
  const RamadanOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Check if we should show decoration (maybe controlled by prefs? User asked for "all screens")
    // For now, just show it always or check date?
    // User requirement: "Adding a minimal Islamic Ramadan-themed overlay to all screens."

    return Stack(
      children: [
        if (child != null) child!,
        Positioned(
          top: -10,
          left: 20,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.15,
              child: Transform.rotate(
                angle: 0.1,
                child: const Icon(
                  FlutterIslamicIcons.lantern,
                  size: 100,
                  color: Color(0xFFFFD700), // Gold
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 60,
          left: -10,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.1,
              child: Transform.rotate(
                angle: -0.2,
                child: const Icon(
                  FlutterIslamicIcons.crescentMoon,
                  size: 80,
                  color: Color(0xFFFFD700),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
