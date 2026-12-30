/// Model for hadith entry
class HadithModel {
  final int id;
  final int hadithId;
  final int idInBook;
  final int chapterId;
  final int bookId;
  final String arabic;
  final String? narratorEn;
  final String? textEn;

  const HadithModel({
    required this.id,
    required this.hadithId,
    required this.idInBook,
    required this.chapterId,
    required this.bookId,
    required this.arabic,
    this.narratorEn,
    this.textEn,
  });

  /// Create from database map
  factory HadithModel.fromMap(Map<String, dynamic> map) {
    return HadithModel(
      id: map['id'] as int,
      hadithId: map['hadith_id'] as int,
      idInBook: map['id_in_book'] as int,
      chapterId: map['chapter_id'] as int,
      bookId: map['book_id'] as int,
      arabic: map['arabic'] as String,
      narratorEn: map['narrator_en'] as String?,
      textEn: map['text_en'] as String?,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hadith_id': hadithId,
      'id_in_book': idInBook,
      'chapter_id': chapterId,
      'book_id': bookId,
      'arabic': arabic,
      'narrator_en': narratorEn,
      'text_en': textEn,
    };
  }

  /// Get full English text with narrator
  String get englishWithNarrator {
    if (narratorEn == null && textEn == null) return '';
    return '${narratorEn ?? ''} ${textEn ?? ''}'.trim();
  }

  /// Check if has English translation
  bool get hasEnglishTranslation => textEn != null && textEn!.isNotEmpty;

  @override
  String toString() =>
      'HadithModel(id: $id, hadithId: $hadithId, bookId: $bookId)';

  HadithModel copyWith({
    int? id,
    int? hadithId,
    int? idInBook,
    int? chapterId,
    int? bookId,
    String? arabic,
    String? narratorEn,
    String? textEn,
  }) {
    return HadithModel(
      id: id ?? this.id,
      hadithId: hadithId ?? this.hadithId,
      idInBook: idInBook ?? this.idInBook,
      chapterId: chapterId ?? this.chapterId,
      bookId: bookId ?? this.bookId,
      arabic: arabic ?? this.arabic,
      narratorEn: narratorEn ?? this.narratorEn,
      textEn: textEn ?? this.textEn,
    );
  }
}
