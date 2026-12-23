import 'package:furqan/features/azkar_duaas/domain/entities/zikr_item_entity.dart';

/// Counts per dhikr for one reading session.
///
/// Lives outside the zikr cards because a PageView disposes the cards the
/// user swipes away; a count kept in the card was lost on every swipe.
class ZikrProgress {
  final Map<int, int> _counts = {};

  int countOf(ZikrItemEntity zikr) => _counts[zikr.id] ?? 0;

  /// The target is at least one tap, even if the data says 0.
  int targetOf(ZikrItemEntity zikr) =>
      zikr.repeatCount < 1 ? 1 : zikr.repeatCount;

  bool isCompleted(ZikrItemEntity zikr) => countOf(zikr) >= targetOf(zikr);

  /// Adds one tap. Returns true only for the tap that reaches the target.
  bool increment(ZikrItemEntity zikr) {
    final count = countOf(zikr) + 1;
    _counts[zikr.id] = count;
    return count == targetOf(zikr);
  }

  void restore(ZikrItemEntity zikr, int count) {
    if (count > 0) {
      _counts[zikr.id] = count;
    } else {
      _counts.remove(zikr.id);
    }
  }

  void reset(ZikrItemEntity zikr) => _counts.remove(zikr.id);
}
