/// Model for hadith book/collection
class BookModel {
  final int id;
  final String name;
  final String titleAr;
  final String titleEn;
  final String? authorAr;
  final String? authorEn;
  final int hadithCount;

  const BookModel({
    required this.id,
    required this.name,
    required this.titleAr,
    required this.titleEn,
    this.authorAr,
    this.authorEn,
    required this.hadithCount,
  });

  /// Create from database map
  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] as int,
      name: map['name'] as String,
      titleAr: map['title_ar'] as String,
      titleEn: map['title_en'] as String,
      authorAr: map['author_ar'] as String?,
      authorEn: map['author_en'] as String?,
      hadithCount: map['hadith_count'] as int? ?? 0,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'title_ar': titleAr,
      'title_en': titleEn,
      'author_ar': authorAr,
      'author_en': authorEn,
      'hadith_count': hadithCount,
    };
  }

  /// Get display title based on locale
  String getTitle(String locale) {
    return locale == 'ar' ? titleAr : titleEn;
  }

  /// Get display author based on locale
  String? getAuthor(String locale) {
    return locale == 'ar' ? authorAr : authorEn;
  }

  @override
  String toString() => 'BookModel(id: $id, name: $name, titleEn: $titleEn)';

  BookModel copyWith({
    int? id,
    String? name,
    String? titleAr,
    String? titleEn,
    String? authorAr,
    String? authorEn,
    int? hadithCount,
  }) {
    return BookModel(
      id: id ?? this.id,
      name: name ?? this.name,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      authorAr: authorAr ?? this.authorAr,
      authorEn: authorEn ?? this.authorEn,
      hadithCount: hadithCount ?? this.hadithCount,
    );
  }
}
