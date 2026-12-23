/// Metadata about a reciter with CDN database URL
class LocalReciterInfo {
  final String id;
  final String nameEn;
  final String nameAr;
  final String style;
  final String dbFileName;
  final String cdnUrl;

  const LocalReciterInfo({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.style,
    required this.dbFileName,
    required this.cdnUrl,
  });
}
