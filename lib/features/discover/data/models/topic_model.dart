import 'package:furqan/features/discover/domain/entities/topic_entity.dart';

class TopicModel extends TopicEntity {
  TopicModel({
    required super.id,
    required super.name,
    super.arabicName,
    super.parentId,
    super.description,
    required super.isThematic,
    required super.isOntology,
    required super.ayahs,
    required super.relatedTopicIds,
  });

  factory TopicModel.fromMap(Map<String, dynamic> map) {
    // Parse ayahs string: "1:1, 1:2, 2:7" -> ["1:1", "1:2", "2:7"]
    final String ayahsStr = map['ayahs'] as String? ?? '';
    final List<String> ayahsList = ayahsStr
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Parse related topics string: "104,192,23" -> [104, 192, 23]
    final String relatedStr = map['related_topics'] as String? ?? '';
    final List<int> relatedIds = relatedStr
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map((e) => int.tryParse(e) ?? -1)
        .where((id) => id != -1)
        .toList();

    return TopicModel(
      id: map['topic_id'] as int,
      name: map['name'] as String,
      arabicName: map['arabic_name'] as String?,
      parentId: map['parent_id'] as int?,
      description: map['description'] as String?,
      isThematic: (map['thematic'] as int? ?? 0) == 1,
      isOntology: (map['ontology'] as int? ?? 0) == 1,
      ayahs: ayahsList,
      relatedTopicIds: relatedIds,
    );
  }
}
