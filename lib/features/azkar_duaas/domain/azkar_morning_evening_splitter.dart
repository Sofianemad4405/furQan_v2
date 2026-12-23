import 'package:furqan/features/azkar_duaas/domain/entities/zikr_item_entity.dart';

/// Splits the combined Hisn al-Muslim Morning & Evening Azkar category (ID 27)
/// into distinct Morning (ID 271) and Evening (ID 272) lists with authentic
/// time-specific wording and no cross-period footnotes.
class MorningEveningAzkarSplitter {
  static const int combinedCategoryId = 27;
  static const int morningCategoryId = 271;
  static const int eveningCategoryId = 272;
  static const int sleepCategoryId = 28;

  static final RegExp _arabicDiacritics = RegExp(
    r'[\u064B-\u065F\u0670\u0640]',
  );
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
  static ({List<ZikrItemEntity> morning, List<ZikrItemEntity> evening}) split(
    List<ZikrItemEntity> combined,
  ) {
    final morning = <ZikrItemEntity>[];
    final evening = <ZikrItemEntity>[];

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

  static bool _isMorningOnly(ZikrItemEntity z) {
    if (morningOnlyIds.contains(z.id)) return true;
    final norm = normalizeArabic(z.arabicText);
    return norm.contains('إذا أصبح') && !norm.contains('أمسى');
  }

  static bool _isEveningOnly(ZikrItemEntity z) {
    if (eveningOnlyIds.contains(z.id)) return true;
    final norm = normalizeArabic(z.arabicText);
    return norm.contains('إذا أمسى') &&
        !norm.contains('وإذا أمسى قال') &&
        !norm.contains('أصبح');
  }

  static ZikrItemEntity _forMorning(ZikrItemEntity z) {
    final cleanedArabic = z.arabicText
        .replaceAll(_eveningFootnoteBrackets, '')
        .trim();
    if (cleanedArabic == z.arabicText) return z;
    return ZikrItemEntity(
      id: z.id,
      arabicText: cleanedArabic,
      translatedText: z.translatedText,
      languageArabicTranslatedText: z.languageArabicTranslatedText,
      repeatCount: z.repeatCount,
      audioUrl: z.audioUrl,
    );
  }

  /// English evening translations for the dual adhkar in
  /// [_eveningArabicOverrides], taken from the evening wording Hisn al-Muslim
  /// gives for each one.
  static const Map<int, String> _eveningEnglishOverrides = {
    77: '‘We have reached the evening and at this very time unto Allah belongs all sovereignty, and all praise is for Allah. None has the right to be worshipped except Allah, alone, without any partner, to Him belong all sovereignty and praise and He is over all things omnipotent. My Lord, I ask You for the good of this night and the good of what follows it and I take refuge in You from the evil of this night and the evil of what follows it. My Lord, I take refuge in You from laziness and senility. My Lord, I take refuge in You from torment in the Fire and punishment in the grave.’',
    78: '(O Allah, by Your leave we have reached the evening and by Your leave we have reached the morning, by Your leave we live and die and unto You is our return.)',
    80: '(O Allah, verily I have reached the evening and call on You, the bearers of Your throne, Your angels, and all of Your creation to witness that You are Allah, none has the right to be worshipped except You, alone, without partner and that Muhammad is Your Servant and Messenger.) (four times)',
    81: '(O Allah, what blessing I or any of Your creation have reached the evening with, is from You alone, without partner, so for You is all praise and unto You all thanks.)(…whoever says this in the evening has indeed offered his night’s thanks.)',
    89: '(We have reached the evening and at this very time all sovereignty belongs to Allah, Lord of the worlds. O Allah, I ask You for the good of tonight, its triumphs and its victories, its light and its blessings and its guidance, and I take refuge in You from the evil of tonight and the evil that follows it.)',
    90: '(We have reached the evening upon the fitrah of Islam, and the word of pure faith, and upon the religion of our Prophet Muhammad and the religion of our forefather Ibraheem, who was a Muslim and of true faith and was not of those who associate others with Allah.)(fitrah: the religion of Islam, the way of Ibraheem.)',
  };

  /// Evening transliterations matching [_eveningArabicOverrides].
  static const Map<int, String> _eveningTransliterationOverrides = {
    77: 'Amsayna wa-amsal-mulku lillah walhamdu lillah la ilaha illal-lah, wahdahu la shareeka lah, lahul-mulku walahul-hamd, wahuwa AAala kulli shayin qadeer, rabbi as-aluka khayra ma fee hathihil-laylah, wakhayra ma baAAdaha, wa-aAAoothu bika min sharri hathihil-laylah, washarri ma baAAdaha, rabbi aAAoothu bika minal-kasal, wasoo-il kibar, rabbi aAAoothu bika min AAathabin fin-nar, waAAathabin fil-qabr.',
    78: '(Allahumma bika amsayna, wabika asbahna, wabika nahya wabika namootu wa-ilaykal-maseer.)',
    80: '(Allahumma innee amsaytu oshhiduk, wa-oshhidu hamalata AAarshik, wamala-ikatak, wajameeAAa khalqik, annaka antal-lahu la ilaha illa ant, wahdaka la shareeka lak, wa-anna Muhammadan AAabduka warasooluk.) (four times)',
    81: '(Allahumma ma amsa bee min niAAmatin, aw bi-ahadin min khalqik, faminka wahdaka la shareeka lak, falakal-hamdu walakash-shukr.)',
    89: '(Amsayna wa-amsal-mulku lillahi rabbil-AAalameen, allahumma innee as-aluka khayra hathihil-laylah, fat-haha, wanasraha, wanooraha, wabarakataha, wahudaha, wa-aAAoothu bika min sharri ma feeha washarri ma baAAdaha.)',
    90: '(Amsayna AAala fitratil-islam, waAAala kalimatil-ikhlas, waAAala deeni nabiyyina Muhammad waAAala millati abeena Ibraheem, haneefan musliman wama kana minal-mushrikeen.)',
  };

  static final RegExp _latinLetters = RegExp('[A-Za-z]');

  /// Uses [override] only in place of Latin-script (English) source text, so
  /// other locales keep their own translation untouched.
  static String _englishOrOriginal(String original, String? override) {
    if (override == null || !_latinLetters.hasMatch(original)) {
      return original;
    }
    return override;
  }

  static ZikrItemEntity _forEvening(ZikrItemEntity z) {
    final eveningArabic = _eveningArabicOverrides[z.id];
    if (eveningArabic == null) return z;

    return ZikrItemEntity(
      id: z.id,
      arabicText: eveningArabic,
      translatedText: _englishOrOriginal(
        z.translatedText,
        _eveningEnglishOverrides[z.id],
      ),
      languageArabicTranslatedText: _englishOrOriginal(
        z.languageArabicTranslatedText,
        _eveningTransliterationOverrides[z.id],
      ),
      repeatCount: z.repeatCount,
      audioUrl: z.audioUrl,
    );
  }
}
