class TafsirBook {
  final String id;
  final String title;
  final String description;
  final String author;
  final String downloadUrl;
  final bool isDownloaded;
  final String? localPath;

  /// Raw i18n keys — resolved via `.tr()` inside widget context.
  final String? titleKey;
  final String? descriptionKey;
  final String? authorKey;

  /// BCP-47 language code this book is written in, e.g. 'ar', 'en', 'fr'.
  final String languageCode;

  /// Lower = shown first when two books share the same [languageCode].
  /// Use 1 for the most-read tafsirs, higher numbers for less popular ones.
  final int popularityRank;

  const TafsirBook({
    required this.id,
    required this.title,
    required this.description,
    required this.author,
    required this.downloadUrl,
    required this.languageCode,
    this.popularityRank = 99,
    this.isDownloaded = false,
    this.localPath,
    this.titleKey,
    this.descriptionKey,
    this.authorKey,
  });

  TafsirBook copyWith({
    String? id,
    String? title,
    String? description,
    String? author,
    String? downloadUrl,
    String? languageCode,
    int? popularityRank,
    bool? isDownloaded,
    String? localPath,
    String? titleKey,
    String? descriptionKey,
    String? authorKey,
  }) {
    return TafsirBook(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      author: author ?? this.author,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      languageCode: languageCode ?? this.languageCode,
      popularityRank: popularityRank ?? this.popularityRank,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      localPath: localPath ?? this.localPath,
      titleKey: titleKey ?? this.titleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      authorKey: authorKey ?? this.authorKey,
    );
  }
}
