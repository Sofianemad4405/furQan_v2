import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ResumeJourneyService QCF Mushaf progress', () {
    test('starts empty before any reading progress is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ResumeJourneyService(prefs);

      expect(service.hasQcfProgress, isFalse);
      expect(service.qcfLastPage, isNull);
      expect(service.qcfLastSurah, isNull);
      expect(service.qcfLastAyah, isNull);
      expect(service.lastActiveMode, isNull);
    });

    test('saves surah, ayah, exact page number, and notifies listeners', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ResumeJourneyService(prefs);

      var notified = 0;
      service.addListener(() => notified++);

      await service.saveQcfProgress(24, 19, pageNumber: 351);

      expect(service.hasQcfProgress, isTrue);
      expect(service.qcfLastSurah, 24);
      expect(service.qcfLastAyah, 19);
      expect(service.qcfLastPage, 351);
      expect(service.lastActiveMode, ActiveMode.qcf);
      expect(notified, 1);
    });

    test('clamps out-of-range page numbers on save and ignores invalid stored values', () async {
      SharedPreferences.setMockInitialValues({'resume_qcf_last_page': 999});
      final prefs = await SharedPreferences.getInstance();
      final service = ResumeJourneyService(prefs);

      expect(service.qcfLastPage, isNull);
      expect(service.hasQcfProgress, isFalse);

      await service.saveQcfProgress(114, 1, pageNumber: 700);
      expect(service.qcfLastPage, 604);

      await service.saveQcfProgress(1, 1, pageNumber: 0);
      expect(service.qcfLastPage, 1);
    });

    test('remains compatible with legacy saved surah without page number', () async {
      SharedPreferences.setMockInitialValues({
        'resume_qcf_last_surah': 18,
        'resume_qcf_last_ayah': 10,
        'resume_last_active_mode': 'qcf',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = ResumeJourneyService(prefs);

      expect(service.hasQcfProgress, isTrue);
      expect(service.qcfLastSurah, 18);
      expect(service.qcfLastAyah, 10);
      expect(service.qcfLastPage, isNull);
      expect(service.lastActiveMode, ActiveMode.qcf);
    });
  });
}
