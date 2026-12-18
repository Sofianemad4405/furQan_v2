import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/listening/domain/entities/moshaf.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/domain/reciter_qiraat_filter.dart';
import 'package:furqan/features/reading/data/data_source/remote/warsh_edition_service.dart';

void main() {
  group('ReciterQiraatFilter', () {
    final reciters = [
      Reciter(
        id: 118,
        name: 'Mahmoud Khalil Al-Hussary',
        nameAr: 'محمود خليل الحصري',
        letter: 'M',
        letterAr: 'م',
        date: DateTime(2026),
        moshafList: const [
          Moshaf(
            id: 118,
            name: "Rewayat Hafs A'n Assem - Murattal",
            nameAr: 'حفص عن عاصم - مرتل',
            server: 'https://server.example/hafs/',
            surahTotal: 114,
            moshafType: 11,
            availableSurahs: ['001'],
          ),
          Moshaf(
            id: 120,
            name: "Rewayat Warsh A'n Nafi' - Murattal",
            nameAr: 'ورش عن نافع - مرتل',
            server: 'https://server.example/warsh/',
            surahTotal: 114,
            moshafType: 12,
            availableSurahs: ['001'],
          ),
          Moshaf(
            id: 119,
            name: 'Almusshaf Al Mojawwad',
            nameAr: 'المصحف المجود',
            server: 'https://server.example/mujawwad/',
            surahTotal: 114,
            moshafType: 13,
            availableSurahs: ['001'],
          ),
        ],
      ),
      Reciter(
        id: 109,
        name: 'Mohammed Ayyub',
        nameAr: 'محمد أيوب',
        letter: 'M',
        letterAr: 'م',
        date: DateTime(2026),
        moshafList: const [
          Moshaf(
            id: 109,
            name: "Rewayat Hafs A'n Assem - Murattal",
            nameAr: 'حفص عن عاصم - مرتل',
            server: 'https://server.example/ayyub/',
            surahTotal: 114,
            moshafType: 11,
            availableSurahs: ['001'],
          ),
        ],
      ),
    ];

    test('filters Warsh and Mujawwad reciters accurately', () {
      final warsh = ReciterQiraatFilter.apply(
        reciters: reciters,
        query: '',
        filter: QiraatFilter.warsh,
      );
      expect(warsh.map((r) => r.id), [118]);

      final mujawwad = ReciterQiraatFilter.apply(
        reciters: reciters,
        query: '',
        filter: QiraatFilter.mujawwad,
      );
      expect(mujawwad.map((r) => r.id), [118]);

      final ayyub = ReciterQiraatFilter.apply(
        reciters: reciters,
        query: 'أيوب',
        filter: QiraatFilter.all,
      );
      expect(ayyub.map((r) => r.id), [109]);
    });
  });

  group('WarshEditionService', () {
    test('parses AlQuran Cloud Warsh surah payload', () {
      final ayahs = WarshEditionService.parseApiResponse({
        'data': {
          'ayahs': [
            {
              'numberInSurah': 1,
              'text': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            },
            {
              'numberInSurah': 2,
              'text': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
            },
          ],
        },
      });
      expect(ayahs.length, 2);
      expect(ayahs.first.numberInSurah, 1);
      expect(ayahs.last.text, contains('الْعَالَمِينَ'));
    });
  });
}
