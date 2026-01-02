/// Entity representing an Azkar category
class AzkarCategoryEntity {
  final int id;
  final String title;
  final String audioUrl;
  final String textUrl;
  final int itemCount;

  const AzkarCategoryEntity({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.textUrl,
    this.itemCount = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarCategoryEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
