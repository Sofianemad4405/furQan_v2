import 'package:furqan/features/azkar_duaas/data/models/zikr_item_model.dart';

/// Splits the combined Hisn al-Muslim Morning & Evening Azkar category (ID 27)
/// into distinct Morning (ID 271) and Evening (ID 272) lists with authentic
/// time-specific wording and no cross-period footnotes.
class MorningEveningAzkarSplitter {
  static const int combinedCategoryId = 27;
  static const int morningCategoryId = 271;
  static const int eveningCategoryId = 272;
  static const int sleepCategoryId = 28;

  static final RegExp _arabicDiacritics = RegExp(r'[\u064B-\u065F\u0670\u0640]');
  static final RegExp _eveningFootnoteBrackets = RegExp(
    r'\s*\[\s*وإذا\s+أمسى[^\]]*\]',
  );

  /// Hisn al-Muslim IDs recited exclusively in the morning.
  static const Set<int> morningOnlyIds = {93, 94, 95};

  /// Hisn al-Muslim IDs recited exclusively in the evening.
  static const Set<int> eveningOnlyIds = {97};

  /// Authentic Arabic evening wording for dual morning/evening adhkar.
  static const Map<int, String> _eveningArabicOverrides = {
    77: '((أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ)).',
    78: '((اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ)).',
    80: '((اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلاَئِكَتِكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لاَ إِلَهَ إِلاَّ أَنْتَ وَحْدَكَ لاَ شَرِيكَ لَكَ، وَأَنَّ مُحَمَّداً عَبْدُكَ وَرَسُولُكَ)) (أربعَ مَرَّاتٍ).',
    81: '((اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لاَ شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ)).',
    89: '((أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ: فَتْحَهَا، وَنَصْرَهَا، وَنُورَهَا، وَبَرَكَتَهَا، وَهُدَاهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهَا وَشَرِّ مَا بَعْدَهَا)).',
    90: '((أَمْسَيْنَا عَلَى فِطْرَةِ الإِسْلاَمِ، وَعَلَى كَلِمَةِ الإِخْلاَصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ صلى الله عليه وسلم، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ، حَنِيفاً مُسْلِماً وَمَا كَانَ مِنَ الْمُشْرِكِينَ)).',
  };

  /// Splits [combined] into separate morning and evening lists.
  static ({List<ZikrItemModel> morning, List<ZikrItemModel> evening}) split(
    List<ZikrItemModel> combined,
  ) {
    final morning = <ZikrItemModel>[];
    final evening = <ZikrItemModel>[];

    for (final z in combined) {
      final isMorningOnly = _isMorningOnly(z);
      final isEveningOnly = _isEveningOnly(z);

      if (isMorningOnly) {
        morning.add(_forMorning(z));
      } else if (isEveningOnly) {
        evening.add(_forEvening(z));
      } else {
        morning.add(_forMorning(z));
        evening.add(_forEvening(z));
      }
    }

    return (morning: morning, evening: evening);
  }

  static String normalizeArabic(String input) =>
      input.replaceAll(_arabicDiacritics, '').trim();

  static bool _isMorningOnly(ZikrItemModel z) {
    if (morningOnlyIds.contains(z.id)) return true;
    final norm = normalizeArabic(z.arabicText);
    return norm.contains('إذا أصبح') && !norm.contains('أمسى');
  }

  static bool _isEveningOnly(ZikrItemModel z) {
    if (eveningOnlyIds.contains(z.id)) return true;
    final norm = normalizeArabic(z.arabicText);
    return norm.contains('إذا أمسى') &&
        !norm.contains('وإذا أمسى قال') &&
        !norm.contains('أصبح');
  }

  static ZikrItemModel _forMorning(ZikrItemModel z) {
    final cleanedArabic = z.arabicText
        .replaceAll(_eveningFootnoteBrackets, '')
        .trim();
    if (cleanedArabic == z.arabicText) return z;
    return ZikrItemModel(
      id: z.id,
      arabicText: cleanedArabic,
      translatedText: z.translatedText,
      languageArabicTranslatedText: z.languageArabicTranslatedText,
      repeatCount: z.repeatCount,
      audioUrl: z.audioUrl,
    );
  }

  static ZikrItemModel _forEvening(ZikrItemModel z) {
    final eveningArabic = _eveningArabicOverrides[z.id];
    if (eveningArabic == null) return z;

    final eveningTranslation = _adaptEnglishForEvening(z.translatedText);
    return ZikrItemModel(
      id: z.id,
      arabicText: eveningArabic,
      translatedText: eveningTranslation,
      languageArabicTranslatedText: z.languageArabicTranslatedText,
      repeatCount: z.repeatCount,
      audioUrl: z.audioUrl,
    );
  }

  static String _adaptEnglishForEvening(String text) {
    if (text.isEmpty) return text;
    var updated = text;
    if (updated.contains('reached the morning') &&
        updated.contains('reached the evening')) {
      updated = updated
          .replaceAll('reached the morning', '__EVENING_TMP__')
          .replaceAll('reached the evening', 'reached the morning')
          .replaceAll('__EVENING_TMP__', 'reached the evening')
          .replaceAll('our resurrection', 'our final return');
    } else {
      updated = updated
          .replaceAll('reached the morning', 'reached the evening')
          .replaceAll('have risen upon', 'have entered the evening upon')
          .replaceAll('We rise upon', 'We enter the evening upon')
          .replaceAll('this day', 'this night');
    }
    return updated;
  }
}
