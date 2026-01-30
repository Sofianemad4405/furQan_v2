class TopicEntity {
  final int id;
  final String name;
  final String? arabicName;
  final int? parentId;
  final String? description;
  final bool isThematic;
  final bool isOntology;
  final List<String> ayahs; // Format "Surah:Ayah"
  final List<int> relatedTopicIds;

  TopicEntity({
    required this.id,
    required this.name,
    this.arabicName,
    this.parentId,
    this.description,
    required this.isThematic,
    required this.isOntology,
    required this.ayahs,
    required this.relatedTopicIds,
  });

  String get category {
    if (isOntology && isThematic) return 'Ontology & Thematic';
    if (isOntology) return 'Ontology';
    if (isThematic) return 'Thematic';
    return 'General';
  }

  int get ayahCount => ayahs.length;
}
