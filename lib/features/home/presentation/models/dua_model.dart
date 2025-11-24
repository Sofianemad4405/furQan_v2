enum DuaCategory {
  morning,
  evening,
  prayer,
  travel,
  protection,
  daily,
  eating,
  sleeping,
}

class Dua {
  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final DuaCategory category;
  final int reward;

  Dua({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.category,
    required this.reward,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'arabic': arabic,
      'transliteration': transliteration,
      'translation': translation,
      'category': category.toString(),
      'reward': reward,
    };
  }
}
