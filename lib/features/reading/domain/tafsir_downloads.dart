import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';

/// Local tafsir provider metadata
class LocalTafsirProviderInfo {
  final String id;
  final String fileName;
  final String cdnUrl;
  final String name;
  final String nameEn;
  final String author;
  final String language;

  const LocalTafsirProviderInfo({
    required this.id,
    required this.fileName,
    required this.cdnUrl,
    required this.name,
    required this.nameEn,
    required this.author,
    required this.language,
  });

  TafsirProviderEntity toEntity(int numericId) {
    return TafsirProviderEntity(
      id: numericId,
      name: name,
      nameEn: nameEn,
      language: language,
      author: author,
      bookName: name,
    );
  }
}

abstract interface class TafsirDownloads {
  LocalTafsirProviderInfo? getTafsirInfoById(int id);
  Future<bool> isTafsirDownloaded(String fileName);
  Future<void> downloadTafsir(
    String tafsirId, {
    void Function(double)? onProgress,
  });
}
