import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/azkar_duaas/domain/tasbih_presets.dart';
import 'package:furqan/features/azkar_duaas/domain/zikr_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tasbih corner reusing ZikrProgress', () {
    test('increments, completes at target, saves, and restores counts', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = ZikrProgress();
      final items = TasbihPresets.defaults;
      final subhan = TasbihPresets.withTarget(items.first, 3);

      expect(progress.increment(subhan), isFalse);
      expect(progress.increment(subhan), isFalse);
      expect(progress.increment(subhan), isTrue);
      expect(progress.isCompleted(subhan), isTrue);

      await TasbihStorage.save(
        progress: progress,
        items: items,
        total: 3,
        selectedId: subhan.id,
      );

      final restoredProgress = ZikrProgress();
      final meta = await TasbihStorage.restoreInto(restoredProgress, items);
      expect(meta.total, 3);
      expect(meta.selectedId, subhan.id);
      expect(restoredProgress.countOf(subhan), 3);
    });
  });
}
