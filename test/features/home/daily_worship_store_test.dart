import 'package:furqan/features/home/domain/daily_worship.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/home/data/daily_worship_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DailyWorshipStore', () {
    test('seeds defaults, toggles daily completion, and resets next day', () async {
      SharedPreferences.setMockInitialValues({});
      final store = DailyWorshipStore(await SharedPreferences.getInstance());
      final day1 = DateTime(2026, 12, 16);
      final day2 = DateTime(2026, 12, 17);

      var tasks = await store.load();
      expect(tasks.any((t) => t.pinned), isTrue);
      expect(tasks.any((t) => t.slot == WorshipSlot.fajr), isTrue);

      final firstId = tasks.first.id;
      tasks = DailyWorship.toggleCompletion(tasks, firstId, day1);
      expect(tasks.first.isCompletedOn(day1), isTrue);
      expect(tasks.first.isCompletedOn(day2), isFalse);

      tasks = DailyWorship.addCustom(
        tasks,
        title: 'Duha Prayer',
        slot: WorshipSlot.dhuhr,
        pinned: true,
        now: day1,
      );
      await store.save(tasks);

      final reloaded = await store.load();
      expect(reloaded.any((t) => t.titleEn == 'Duha Prayer' && t.pinned), isTrue);
      expect(reloaded.first.isCompletedOn(day1), isTrue);
    });
  });
}
