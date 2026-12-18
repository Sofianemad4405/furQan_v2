import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/presentation/widgets/tajweed_text.dart';

void main() {
  group('TajweedText Dar al-Ma\'rifa parser', () {
    const dbRuleNames = [
      'ghunnah',
      'ham_wasl',
      'idgham_ghunnah',
      'idgham_mutajanisayn',
      'idgham_mutaqaribayn',
      'idgham_shafawi',
      'idgham_wo_ghunnah',
      'ikhafa',
      'ikhafa_shafawi',
      'iqlab',
      'laam_shamsiyah',
      'madda_necessary',
      'madda_normal',
      'madda_obligatory_monfasel',
      'madda_obligatory_mottasel',
      'madda_permissible',
      'qalaqah',
      'slnt',
    ];

    test('maps every rule class in qpc-hafs-tajweed.db to a color', () {
      for (final rule in dbRuleNames) {
        expect(
          TajweedText.tajweedColors.containsKey(rule),
          isTrue,
          reason: 'Missing color mapping for DB rule: $rule',
        );
      }
    });

    test('parses mixed plain and tagged words with dark/light default color', () {
      const sample =
          '<rule class=ham_wasl>ٱ</rule><rule class=laam_shamsiyah>ل</rule>رَّحۡمَ<rule class=madda_normal>ـٰ</rule>نِ';
      final spans = TajweedText.parseSpans(sample, defaultColor: Colors.white);
      expect(spans.length, 5);
      expect(spans[0].text, 'ٱ');
      expect(spans[0].style?.color, TajweedText.tajweedColors['ham_wasl']);
      expect(spans[2].text, 'رَّحۡمَ');
      expect(spans[2].style?.color, Colors.white);
      expect(spans[3].text, 'ـٰ');
      expect(spans[3].style?.color, TajweedText.tajweedColors['madda_normal']);
    });
  });
}
