/// Model for hadith chapter
class ChapterModel {
  final int id;
  final int chapterId;
  final int bookId;
  final String titleAr;
  final String titleEn;

  const ChapterModel({
    required this.id,
    required this.chapterId,
    required this.bookId,
    required this.titleAr,
    required this.titleEn,
  });

  /// Create from database map
  factory ChapterModel.fromMap(Map<String, dynamic> map) {
    return ChapterModel(
      id: map['id'] as int,
      chapterId: map['chapter_id'] as int,
      bookId: map['book_id'] as int,
      titleAr: map['title_ar'] as String,
      titleEn: map['title_en'] as String,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'book_id': bookId,
      'title_ar': titleAr,
      'title_en': titleEn,
    };
  }

  /// Get display title based on locale
  String getTitle(String locale) {
    return locale == 'ar' ? titleAr : titleEn;
  }

  @override
  String toString() =>
      'ChapterModel(id: $id, chapterId: $chapterId, titleEn: $titleEn)';

  ChapterModel copyWith({
    int? id,
    int? chapterId,
    int? bookId,
    String? titleAr,
    String? titleEn,
  }) {
    return ChapterModel(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      bookId: bookId ?? this.bookId,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
    );
  }
}
