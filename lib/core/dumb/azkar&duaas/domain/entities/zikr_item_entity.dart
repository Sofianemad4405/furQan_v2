/// Entity representing a single Zikr item
class ZikrItemEntity {
  final int id;
  final String arabicText;
  final String translatedText;
  final String languageArabicTranslatedText;
  final int repeatCount;
  final String audioUrl;

  const ZikrItemEntity({
    required this.id,
    required this.arabicText,
    required this.translatedText,
    required this.languageArabicTranslatedText,
    required this.repeatCount,
    required this.audioUrl,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZikrItemEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
