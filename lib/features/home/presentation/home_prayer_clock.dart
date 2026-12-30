import 'package:flutter/widgets.dart';
import 'package:furqan/core/entities/prayer_status_entity.dart';
import 'package:furqan/core/entities/timings_entity.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/core/widgets/visible_timer.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';

/// One visible timer for both Home views. Only countdown labels tick each second.
class HomePrayerClock extends ValueNotifier<PrayerStatusEntity?> {
  HomePrayerClock(this._repository) : super(null);

  final UnifiedPrayerTimesRepository _repository;
  final remaining = ValueNotifier(Duration.zero);
  TimingsEntity? _timings;
  late final _timer = VisibleTimer(
    const Duration(seconds: 1),
    tick,
    onStart: tick,
  );

  void update(BuildContext context, PrayerTimesState state) {
    final timings = state is PrayerTimesLoaded
        ? state.prayerResponseEntity.timings
        : null;
    final changed = _timings != timings;
    _timings = timings;
    _timer.update(context, enabled: timings != null);
    if (timings == null) {
      value = null;
      remaining.value = Duration.zero;
    } else if (changed) {
      tick();
    }
  }

  void tick([DateTime? now]) {
    final timings = _timings;
    if (timings == null) return;
    final status = _repository.determinePrayerStatus(
      timings,
      now ?? DateTime.now(),
    );
    if (value?.type != status.type ||
        value?.targetTime != status.targetTime ||
        value?.prayerNameKey != status.prayerNameKey) {
      value = status;
    }
    remaining.value = status.remaining;
  }

  @override
  void dispose() {
    _timer.dispose();
    remaining.dispose();
    super.dispose();
  }
}
