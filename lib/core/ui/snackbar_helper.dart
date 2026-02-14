import 'package:flutter/material.dart';

class SnackBarHelper {
  static bool _isSnackBarVisible = false;

  static void showSnackBarOnce(
    BuildContext context,
    String message, {
    Color? backgroundColor,
    SnackBarBehavior? behavior,
    EdgeInsetsGeometry? margin,
    ShapeBorder? shape,
    TextStyle? textStyle,
    Duration duration = const Duration(milliseconds: 4000),
    SnackBarAction? action,
    Widget? content,
    DismissDirection? dismissDirection,
  }) {
    if (_isSnackBarVisible) return;

    _isSnackBarVisible = true;

    ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: content ?? Text(message, style: textStyle),
            backgroundColor: backgroundColor,
            behavior: behavior,
            margin: margin,
            shape: shape,
            duration: duration,
            action: action,
            dismissDirection: dismissDirection,
          ),
        )
        .closed
        .then((_) {
          _isSnackBarVisible = false;
        });
  }
}
