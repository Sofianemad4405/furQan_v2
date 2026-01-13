import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({
    super.key,
    required this.child,
    this.decoration,
    this.borderColor,
    this.height,
    this.color,
    // this.padding,
  });
  final Widget child;
  final Decoration? decoration;
  final Color? borderColor;
  final double? height;
  final Color? color;
  // final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          height: height,
          // width: width ?? null,
          // padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            // color: isDark
            //     ? const Color(0x33000000) // dark glass
            //     : const Color(0xB3FFFFFF), // light glass
            borderRadius: BorderRadius.circular(16),
            // border: Border.all(
            //   color: isDark ? const Color(0x1AFFFFFF) : const Color(0x33FFFFFF),
            //   width: 1,
            // ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
