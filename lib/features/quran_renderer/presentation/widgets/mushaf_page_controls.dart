import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Match the system icons to the page, independently of the app theme.
class MushafSystemBars extends StatelessWidget {
  const MushafSystemBars({
    super.key,
    required this.background,
    required this.child,
  });

  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
    final style = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: style.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}

/// Reserve space for the buttons outside the printed page and its gestures.
class MushafPageControls extends StatelessWidget {
  const MushafPageControls({
    super.key,
    required this.controller,
    required this.color,
    required this.child,
  });

  final PageController controller;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: labels.previousPageTooltip,
          color: color,
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => controller.previousPage(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          ),
        ),
        Expanded(child: child),
        IconButton(
          tooltip: labels.nextPageTooltip,
          color: color,
          icon: const Icon(Icons.arrow_forward_ios_rounded),
          onPressed: () => controller.nextPage(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          ),
        ),
      ],
    );
  }
}
