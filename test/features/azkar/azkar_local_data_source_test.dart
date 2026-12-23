import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_local_data_source_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'shares immutable categories by language and preserves enrichment',
    () async {
      final source = AzkarLocalDataSourceImpl();
      final first = source.getAzkarCategories(locale: 'ar');
      final second = source.getAzkarCategories(locale: 'ar');
      final english = source.getAzkarCategories(locale: 'en');
      final arabic = await first;
      expect(await second, same(arabic));
      expect(await source.getAzkarCategories(locale: 'ar'), same(arabic));
      expect((await english).first.title, isNot(arabic.first.title));
      expect(arabic.clear, throwsUnsupportedError);
      expect(arabic.first.azkar!.clear, throwsUnsupportedError);
      for (final (id, count) in [(271, 23), (272, 21)]) {
        final items = await source.getAzkarItems(categoryId: id, locale: 'ar');
        expect(items, hasLength(count));
        expect(items.any((item) => item.translatedText.isNotEmpty), isTrue);
        items.clear();
        expect(
          await source.getAzkarItems(categoryId: id, locale: 'ar'),
          hasLength(count),
        );
      }
    },
  );
}
