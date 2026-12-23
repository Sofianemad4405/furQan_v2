import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/domain/entities/moshaf.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Moshaf recording(int id, List<String> numbers) => Moshaf(
    id: id,
    name: 'Test',
    nameAr: 'تجربة',
    server: 'https://example.com',
    surahTotal: numbers.length,
    moshafType: 1,
    availableSurahs: numbers,
  );
  final a = recording(1, ['001', '004', '006']);
  final b = recording(2, ['004', '005']);
  final reciter = Reciter(
    id: 1,
    name: 'Test',
    nameAr: 'تجربة',
    letter: 'T',
    letterAr: 'ت',
    date: DateTime(2020),
    moshafList: [a, b],
  );
  test(
    'skipping in either direction honors preferred voice and missing tracks',
    () {
      expect(reciter.adjacentSurah(1, forward: true, preferred: b), (
        number: 4,
        moshaf: b,
      ));
      expect(reciter.adjacentSurah(6, forward: false, preferred: a), (
        number: 5,
        moshaf: b,
      ));
      expect(reciter.adjacentSurah(4, forward: false, preferred: b), (
        number: 1,
        moshaf: a,
      ));
      expect(reciter.adjacentSurah(1, forward: false), isNull);
      expect(reciter.adjacentSurah(114, forward: true), isNull);
    },
  );
  test(
    'resume uses milliseconds for its own surah and preserves legacy seconds',
    () async {
      SharedPreferences.setMockInitialValues({
        'surah_1_position': '12',
        'surah_4_position': 24,
        'surah_5_position': -5,
      });
      final resume = ResumeJourneyService(
        await SharedPreferences.getInstance(),
      );
      await resume.saveListeningProgress(surah: 4, ayah: 1, positionMs: 12456);
      expect(
        resume.listeningStart(4, fromResume: true),
        const Duration(milliseconds: 12456),
      );
      expect(resume.listeningStart(1, fromResume: true), Duration.zero);
      expect(
        resume.listeningStart(1, fromResume: false),
        const Duration(seconds: 12),
      );
      expect(
        resume.listeningStart(4, fromResume: false),
        const Duration(seconds: 24),
      );
      expect(resume.listeningStart(5, fromResume: false), Duration.zero);
    },
  );
}
