import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/hadith/data/services/hadith_explanation_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HadithFontPreferences', () {
    test('loads default, clamps bounds, and persists', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await HadithFontPreferences.load(), 22.0);

      expect(await HadithFontPreferences.save(40.0), 32.0);
      expect(await HadithFontPreferences.load(), 32.0);

      expect(await HadithFontPreferences.save(10.0), 16.0);
      expect(await HadithFontPreferences.load(), 16.0);
    });
  });

  group('HadithExplanationService', () {
    test('builds diacritic-free query snippet', () {
      const raw = 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى';
      final query = HadithExplanationService.buildSearchQuery(raw);
      expect(query, contains('الأعمال'));
      expect(query, contains('بالنيات'));
      expect(query.split(' ').length, lessThanOrEqualTo(7));
    });

    test('parses Dorar HTML fields cleanly', () {
      const html = '''
      <div class="hadith">1 - إنما الأعمال بالنيات</div>
      <div class="hadith-info">
        <span>الراوي: عمر بن الخطاب</span><br/>
        <span>المحدث: البخاري</span><br/>
        <span>المصدر: صحيح البخاري</span><br/>
        <span>خلاصة حكم المحدث: [صحيح]</span>
      </div>
      --------------
      <div>2 - another result</div>
      ''';

      final parsed = HadithExplanationService.parseDorarHtml(html);
      expect(parsed, isNotNull);
      expect(parsed!.narrator, 'عمر بن الخطاب');
      expect(parsed.muhaddith, 'البخاري');
      expect(parsed.source, 'صحيح البخاري');
      expect(parsed.ruling, '[صحيح]');
    });

    test('queries different matns despite a shared chain of narration', () {
      const isnad =
          'حَدَّثَنَا عَبْدُ اللَّهِ بْنُ يُوسُفَ قَالَ أَخْبَرَنَا مَالِكٌ عَنْ نَافِعٍ عَنْ عَبْدِ اللَّهِ بْنِ عُمَرَ أَنَّ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ ';
      final a = HadithExplanationService.buildSearchQuery(
        '$isnad إِذَا جَاءَ أَحَدُكُمُ الْجُمُعَةَ فَلْيَغْتَسِلْ',
      );
      final b = HadithExplanationService.buildSearchQuery(
        '$isnad صَلاَةُ الْجَمَاعَةِ تَفْضُلُ صَلاَةَ الْفَذِّ بِسَبْعٍ وَعِشْرِينَ دَرَجَةً',
      );
      expect(a, isNot(b));
      expect(a, startsWith('إذا جاء'));
      expect(b, startsWith('صلاة الجماعة'));
    });

    test('drops "no results" responses', () {
      expect(
        HadithExplanationService.parseDorarEntries('<div>لا توجد نتائج</div>'),
        isEmpty,
      );
      expect(
        HadithExplanationService.parseDorarHtml('<div>لا توجد نتائج</div>'),
        isNull,
      );
    });

    test('only accepts a result whose text matches the requested hadith', () {
      const html = '''
      <div>1 - صلاة الجماعة تفضل صلاة الفذ بسبع وعشرين درجة</div>
      <span>الراوي: عبدالله بن عمر</span><br/>
      <span>المحدث: البخاري</span><br/>
      <span>خلاصة حكم المحدث: [صحيح]</span>
      --------------
      <div>2 - إذا جاء أحدكم الجمعة فليغتسل</div>
      <span>الراوي: عبدالله بن عمر</span><br/>
      <span>المحدث: مسلم</span><br/>
      <span>خلاصة حكم المحدث: [صحيح]</span>
      ''';
      final entries = HadithExplanationService.parseDorarEntries(html);
      expect(entries, hasLength(2));

      final match = HadithExplanationService.selectMatchingEntry(
        'عن ابن عمر أن رسول الله صلى الله عليه وسلم قال إِذَا جَاءَ أَحَدُكُمُ الْجُمُعَةَ فَلْيَغْتَسِلْ',
        entries,
      );
      expect(match, isNotNull);
      expect(match!.muhaddith, 'مسلم');

      final none = HadithExplanationService.selectMatchingEntry(
        'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
        entries,
      );
      expect(none, isNull);
    });
  });
}
