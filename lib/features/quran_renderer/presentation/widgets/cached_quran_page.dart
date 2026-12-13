import 'package:flutter/material.dart';

/// Keeps a rendered Mushaf page alive inside a [PageView] and isolates its
/// paint layer with a [RepaintBoundary].
class CachedQuranPage extends StatefulWidget {
  final Widget child;

  const CachedQuranPage({super.key, required this.child});

  @override
  State<CachedQuranPage> createState() => _CachedQuranPageState();
}

class _CachedQuranPageState extends State<CachedQuranPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(child: widget.child);
  }
}
