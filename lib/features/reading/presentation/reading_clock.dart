import 'package:flutter/widgets.dart';
import 'package:furqan/core/widgets/visible_timer.dart';

/// Persist visible reading time once per minute and flush on interruptions.
/// Only the verse reader displays a live clock and needs one-second ticks.
class ReadingClock extends ValueNotifier<int> {
  ReadingClock({required this.saveMinutes, VoidCallback? onSecond}) : super(0) {
    final interval = onSecond == null ? 10 : 1;
    _timer = VisibleTimer(Duration(seconds: interval), () {
      _pendingSeconds += interval;
      value += interval;
      onSecond?.call();
      if (_pendingSeconds >= 60) _flush();
    }, onStop: _flush);
  }

  final ValueChanged<double> saveMinutes;
  late final VisibleTimer _timer;
  int _pendingSeconds = 0;

  void update(BuildContext context, {bool enabled = true}) =>
      _timer.update(context, enabled: enabled);

  void _flush() {
    if (_pendingSeconds == 0) return;
    final minutes = _pendingSeconds / 60;
    _pendingSeconds = 0;
    saveMinutes(minutes);
  }

  void reset() {
    _flush();
    value = 0;
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }
}
