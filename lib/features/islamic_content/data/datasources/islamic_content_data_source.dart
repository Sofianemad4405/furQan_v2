import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/features/ramadan/data/models/ramadan_section.dart';

/// Generic data source for loading Islamic JSON content from a given asset folder.
/// Reuses the RamadanSection / RamadanCategory models since all JSON files
/// share the same structure: [{number, label, text}, ...].
class IslamicContentDataSource {
  final String assetFolder;
  final List<String> fileNames;

  const IslamicContentDataSource({
    required this.assetFolder,
    required this.fileNames,
  });

  /// Load all categories from the asset folder.
  Future<List<RamadanCategory>> loadAllCategories() async {
    final List<RamadanCategory> categories = [];

    for (final fileName in fileNames) {
      try {
        final jsonString = await rootBundle.loadString(
          '$assetFolder/$fileName',
        );
        final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
        final sections = jsonList
            .map((e) => RamadanSection.fromJson(e as Map<String, dynamic>))
            .toList();

        // Derive display name from file name (remove .json extension and leading numbers)
        final displayNameAr = fileName
            .replaceAll('.json', '')
            .replaceFirst(RegExp(r'^\d+_'), '');
        final displayNameEn = _englishTitles[fileName] ?? displayNameAr;

        categories.add(
          RamadanCategory(
            fileName: fileName,
            displayNameAr: displayNameAr,
            displayNameEn: displayNameEn,
            sections: sections,
          ),
        );
      } catch (e) {
        // Skip files that fail to load
        continue;
      }
    }

    return categories;
  }
}

/// Pre-configured data sources for each content type.
class SeerahDataSource extends IslamicContentDataSource {
  const SeerahDataSource()
    : super(
        assetFolder: 'assets/jsons',
        fileNames: const [
          '07_حياة الرسول صلى الله عليه وسلم.json',
          '23_نبذة عن حياة الرسول صلى الله عليه وسلم.json',
          '14_غزوات الرسول صلى الله عليه وسلم.json',
          '10_سيرة زوجات وأولاد الرسول صلى الله عليه وسلم.json',
        ],
      );
}

class IslamicStoriesDataSource extends IslamicContentDataSource {
  const IslamicStoriesDataSource()
    : super(
        assetFolder: 'assets/jsons',
        fileNames: const [
          '17_قصص الأنبياء.json',
          '21_قصص القرآن.json',
          '19_قصص الصحابة.json',
          '20_قصص الصحابيات.json',
          '18_قصص الحيوان.json',
          '22_معجزات الأنبياء.json',
        ],
      );
}

class GeneralIslamicDataSource extends IslamicContentDataSource {
  const GeneralIslamicDataSource()
    : super(
        assetFolder: 'assets/jsons',
        fileNames: const [
          '04_الإيمان بالله تعالى.json',
          '08_رياض الصالحين.json',
          '16_فضائل الاعمال عند الله تعالى.json',
          '01_55 وصية من النبى.json',
          '05_الجنة ماهى وما درجاتها ووصفها.json',
          '09_سنن مؤكدة.json',
          '06_الرقية الشرعية.json',
          '15_فرص ذهبية.json',
          '13_علمنى شيء فى الإسلام.json',
        ],
      );
}

const Map<String, String> _englishTitles = {
  // Seerah
  '07_حياة الرسول صلى الله عليه وسلم.json': 'Life of the Prophet (PBUH)',
  '23_نبذة عن حياة الرسول صلى الله عليه وسلم.json':
      'Summary of the Prophet\'s Life',
  '14_غزوات الرسول صلى الله عليه وسلم.json': 'Battles of the Prophet (PBUH)',
  '10_سيرة زوجات وأولاد الرسول صلى الله عليه وسلم.json':
      'Family of the Prophet (PBUH)',

  // Islamic Stories
  '17_قصص الأنبياء.json': 'Stories of the Prophets',
  '21_قصص القرآن.json': 'Stories from the Quran',
  '19_قصص الصحابة.json': 'Stories of the Companions',
  '20_قصص الصحابيات.json': 'Stories of Female Companions',
  '18_قصص الحيوان.json': 'Stories of Animals in Quran',
  '22_معجزات الأنبياء.json': 'Miracles of Prophets',

  // General Islamic
  '04_الإيمان بالله تعالى.json': 'Faith in Allah',
  '08_رياض الصالحين.json': 'Riyad as-Salihin',
  '16_فضائل الاعمال عند الله تعالى.json': 'Virtues of Good Deeds',
  '01_55 وصية من النبى.json': '55 Commandments of the Prophet',
  '05_الجنة ماهى وما درجاتها ووصفها.json': 'Paradise: Descriptions & Levels',
  '09_سنن مؤكدة.json': 'Confirmed Sunnahs',
  '06_الرقية الشرعية.json': 'Ruqyah Shariyan',
  '15_فرص ذهبية.json': 'Golden Opportunities',
  '13_علمنى شيء فى الإسلام.json': 'Teach Me Islam',
};
