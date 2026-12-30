import 'package:flutter/material.dart';

/// PageView owns the viewport cache. Retaining offscreen pages indefinitely
/// also retains their render trees and gesture recognizers.
class CachedQuranPage extends StatelessWidget {
  final Widget child;

  const CachedQuranPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: child);
}
