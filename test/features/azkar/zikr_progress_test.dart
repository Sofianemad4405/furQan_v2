import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/zikr_progress.dart';

ZikrItemEntity zikr(int id, int repeat) => ZikrItemEntity(
  id: id,
  arabicText: '',
  translatedText: '',
  languageArabicTranslatedText: '',
  repeatCount: repeat,
  audioUrl: '',
);

void main() {
  test('reports completion once, on the tap that reaches the target', () {
    final progress = ZikrProgress();
    final hasbi = zikr(83, 7);

    final completions = [for (var i = 0; i < 9; i++) progress.increment(hasbi)];

    expect(completions.where((c) => c).length, 1);
    expect(completions[6], isTrue);
    expect(progress.countOf(hasbi), 9);
    expect(progress.isCompleted(hasbi), isTrue);
  });

  test('keeps each dhikr count while the user moves between them', () {
    final progress = ZikrProgress();
    final first = zikr(1, 3);
    final second = zikr(2, 3);

    progress.increment(first);
    progress.increment(first);
    progress.increment(second);

    expect(progress.countOf(first), 2);
    expect(progress.countOf(second), 1);
  });

  test('reset clears only that dhikr', () {
    final progress = ZikrProgress();
    final first = zikr(1, 3);
    final second = zikr(2, 3);
    progress.increment(first);
    progress.increment(second);

    progress.reset(first);

    expect(progress.countOf(first), 0);
    expect(progress.countOf(second), 1);
    expect(progress.isCompleted(first), isFalse);
  });

  test('a repeat count of 0 still needs one tap', () {
    final progress = ZikrProgress();
    final broken = zikr(5, 0);

    expect(progress.targetOf(broken), 1);
    expect(progress.isCompleted(broken), isFalse);
    expect(progress.increment(broken), isTrue);
  });
}
