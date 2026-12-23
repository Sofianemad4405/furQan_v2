import 'package:furqan/features/ramadan/domain/ramadan_section.dart';
import 'package:furqan/features/ramadan_admonition/data/datasources/admonition_local_data_source.dart';
import 'package:furqan/features/ramadan_admonition/domain/ramadan_admonition_model.dart';

/// Build the topic index from the same bilingual readings as the day viewer.
class RamadanLocalDataSource {
  final _readings = AdmonitionLocalDataSource();

  Future<List<RamadanCategory>> loadAllCategories() async {
    final days = await _readings.loadAllAdmonitions();
    if (days.isEmpty) throw const FormatException('No Ramadan readings');

    RamadanCategory category(
      String nameAr,
      String nameEn,
      String Function(RamadanAdmonition day, bool arabic) content,
    ) => RamadanCategory(
      fileName: 'ramadan_admonitions.json',
      displayNameAr: nameAr,
      displayNameEn: nameEn,
      sections: [
        for (final day in days)
          RamadanSection(
            titleAr: day.titleAr,
            titleEn: day.titleEn,
            contentAr: content(day, true),
            contentEn: content(day, false),
          ),
      ],
    );

    return [
      category(
        'تأملات يومية',
        'Daily reflections',
        (day, ar) => [
          day.getVerse(ar),
          day.getVerseSource(ar),
          day.getHadith(ar),
          day.getHadithSource(ar),
          day.getExplanation(ar),
        ].join('\n\n'),
      ),
      category(
        'أدعية رمضان',
        'Ramadan duas',
        (day, ar) => [day.getDua(ar), day.getDuaSource(ar)].join('\n\n'),
      ),
      category('أعمال يومية', 'Daily actions', (day, ar) => day.getAction(ar)),
    ];
  }
}
