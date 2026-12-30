import 'dart:async';

import 'package:flutter/widgets.dart';

/// A periodic UI callback that stops on inactive tabs, routes and app states.
class VisibleTimer {
  VisibleTimer(this.interval, this.tick, {this.onStart, this.onStop}) {
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _sync());
  }

  final Duration interval;
  final VoidCallback tick;
  final VoidCallback? onStart;
  final VoidCallback? onStop;
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _visible = false;

  static bool isVisible(BuildContext context) =>
      TickerMode.of(context) && (ModalRoute.isCurrentOf(context) ?? true);

  /// Call from didChangeDependencies and whenever the feature is toggled.
  void update(BuildContext context, {bool enabled = true}) {
    _visible = isVisible(context) && enabled;
    _sync();
  }

  void _sync() {
    if (!_visible ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _stop();
    } else if (_timer == null) {
      _timer = Timer.periodic(interval, (_) => tick());
      onStart?.call();
    }
  }

  void _stop() {
    if (_timer == null) return;
    _timer!.cancel();
    _timer = null;
    onStop?.call();
  }

  void dispose() {
    _lifecycle.dispose();
    _stop();
  }
}
