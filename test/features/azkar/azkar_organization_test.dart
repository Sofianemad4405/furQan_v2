import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/azkar_duaas/data/models/azkar_category_model.dart';
import 'package:furqan/features/azkar_duaas/data/models/zikr_item_model.dart';
import 'package:furqan/features/azkar_duaas/domain/azkar_context_planner.dart';
import 'package:furqan/features/azkar_duaas/domain/azkar_morning_evening_splitter.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/azkar_category_entity.dart';

void main() {
  group('MorningEveningAzkarSplitter', () {
    test('separates real ar_azkar.json ID 27 cleanly with authentic wording', () {
      final raw = jsonDecode(
        File('assets/quran/ar_azkar.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final categories = (raw['العربية'] as List)
          .map((e) => AzkarCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final combined = categories
          .firstWhere(
            (c) => c.id == MorningEveningAzkarSplitter.combinedCategoryId,
          )
          .azkar!
          .whereType<ZikrItemModel>()
          .toList();

      final split = MorningEveningAzkarSplitter.split(combined);

      expect(split.morning.length, 23);
      expect(split.evening.length, 21);

      final morningIds = split.morning.map((z) => z.id).toSet();
      final eveningIds = split.evening.map((z) => z.id).toSet();

      // Evening-only excluded from morning; morning-only excluded from evening.
      expect(morningIds.contains(97), isFalse);
      expect(eveningIds.contains(97), isTrue);
      for (final id in MorningEveningAzkarSplitter.morningOnlyIds) {
        expect(morningIds.contains(id), isTrue);
        expect(eveningIds.contains(id), isFalse);
      }

      // No cross-period footnotes remain in either list.
      for (final z in split.morning) {
        expect(z.arabicText.contains('وإذا أمسى'), isFalse);
      }
      for (final z in split.evening) {
        expect(z.arabicText.contains('وإذا أمسى'), isFalse);
        expect(
          MorningEveningAzkarSplitter.normalizeArabic(z.arabicText)
              .contains('إذا أصبح'),
          isFalse,
        );
      }

      // Dual items in evening use authentic evening wording.
      final eveningById = {for (final z in split.evening) z.id: z.arabicText};
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[77]!),
        contains('أمسينا وأمسى الملك لله'),
      );
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[77]!),
        contains('هذه الليلة'),
      );
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[78]!),
        contains('وإليك المصير'),
      );
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[80]!),
        contains('إني أمسيت'),
      );
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[81]!),
        contains('ما أمسى بي'),
      );
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[89]!),
        contains('خير هذه الليلة'),
      );
      expect(
        MorningEveningAzkarSplitter.normalizeArabic(eveningById[90]!),
        contains('أمسينا على فطرة'),
      );
    });

    test('gives real en_azkar.json evening adhkar evening-only English', () {
      final raw = jsonDecode(
        File('assets/quran/en_azkar.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final categories = (raw.values.first as List)
          .map((e) => AzkarCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final combined = categories
          .firstWhere(
            (c) => c.id == MorningEveningAzkarSplitter.combinedCategoryId,
          )
          .azkar!
          .whereType<ZikrItemModel>()
          .toList();

      final evening = {
        for (final z in MorningEveningAzkarSplitter.split(combined).evening)
          z.id: z,
      };

      for (final id in const [77, 78, 80, 81, 89, 90]) {
        final zikr = evening[id]!;
        expect(zikr.translatedText, contains('evening'), reason: 'ID $id');
        expect(
          zikr.translatedText,
          isNot(contains('reached the morning and')),
          reason: 'ID $id',
        );
        expect(zikr.translatedText, isNot(contains('[In the evening')));
        expect(
          zikr.languageArabicTranslatedText.toLowerCase(),
          isNot(contains('asbaha')),
          reason: 'ID $id',
        );
      }

      // ID 78 previously had its morning and evening halves swapped into a
      // contradictory text.
      expect(
        evening[78]!.translatedText,
        '(O Allah, by Your leave we have reached the evening and by Your '
        'leave we have reached the morning, by Your leave we live and die '
        'and unto You is our return.)',
      );
    });
  });

  group('AzkarContextPlanner', () {
    test('selects morning after Fajr, evening after Asr, sleep after Isha', () {
      const fajr = '05:00';
      const dhuhr = '12:00';
      const asr = '15:15';
      const isha = '19:00';

      expect(
        AzkarContextPlanner.activeSlot(
          now: DateTime(2026, 12, 16, 5, 30),
          fajr: fajr,
          dhuhr: dhuhr,
          asr: asr,
          isha: isha,
        ),
        AzkarTimeSlot.morning,
      );
      expect(
        AzkarContextPlanner.activeSlot(
          now: DateTime(2026, 12, 16, 16, 0),
          fajr: fajr,
          dhuhr: dhuhr,
          asr: asr,
          isha: isha,
        ),
        AzkarTimeSlot.evening,
      );
      expect(
        AzkarContextPlanner.activeSlot(
          now: DateTime(2026, 12, 16, 21, 30),
          fajr: fajr,
          dhuhr: dhuhr,
          asr: asr,
          isha: isha,
        ),
        AzkarTimeSlot.sleep,
      );
      expect(
        AzkarContextPlanner.activeSlot(
          now: DateTime(2026, 12, 16, 2, 0),
          fajr: fajr,
          dhuhr: dhuhr,
          asr: asr,
          isha: isha,
        ),
        AzkarTimeSlot.sleep,
      );
    });

    test('pins active daily category first while preserving other categories', () {
      AzkarCategoryEntity cat(int id, String title) => AzkarCategoryEntity(
        id: id,
        title: title,
        audioUrl: '',
        textUrl: '',
      );

      final input = [
        cat(1, 'Waking up'),
        cat(271, 'Morning'),
        cat(272, 'Evening'),
        cat(28, 'Sleep'),
        cat(50, 'Travel'),
      ];

      expect(
        AzkarContextPlanner.orderCategories(
          input,
          AzkarTimeSlot.morning,
        ).map((c) => c.id).toList(),
        [271, 272, 28, 1, 50],
      );
      expect(
        AzkarContextPlanner.orderCategories(
          input,
          AzkarTimeSlot.evening,
        ).map((c) => c.id).toList(),
        [272, 271, 28, 1, 50],
      );
      expect(
        AzkarContextPlanner.orderCategories(
          input,
          AzkarTimeSlot.sleep,
        ).map((c) => c.id).toList(),
        [28, 271, 272, 1, 50],
      );
    });

    test('computes reminder times from Fajr/Asr/Isha with safe fallbacks', () {
      final schedule = AzkarContextPlanner.computeReminderTimes(
        fajr: '05:10',
        asr: '15:20',
        isha: '19:15',
      );
      expect(schedule.morning, (hour: 5, minute: 30));
      expect(schedule.evening, (hour: 15, minute: 40));
      expect(schedule.sleep, (hour: 22, minute: 0));

      final lateIsha = AzkarContextPlanner.computeReminderTimes(
        fajr: '03:45',
        asr: '17:10',
        isha: '21:40',
      );
      expect(lateIsha.sleep, (hour: 22, minute: 25));

      final fallback = AzkarContextPlanner.computeReminderTimes();
      expect(fallback.morning, AzkarContextPlanner.fallbackMorning);
      expect(fallback.evening, AzkarContextPlanner.fallbackEvening);
      expect(fallback.sleep, AzkarContextPlanner.fallbackSleep);
    });
  });
}
