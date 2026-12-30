import 'entities/local_reciter_info.dart';
export 'entities/local_reciter_info.dart';

abstract interface class ReciterDownloads {
  /// Available reciters with CDN database URLs
  static const List<LocalReciterInfo> availableReciters = [
    LocalReciterInfo(
      id: 'abdul_basit',
      nameEn: 'Abdul Basit',
      nameAr: 'عبد الباسط عبد الصمد',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-abdul-basit-abdul-samad-murattal-hafs-950.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-abdul-basit-abdul-samad-murattal-hafs-950.db',
    ),
    LocalReciterInfo(
      id: 'sudais',
      nameEn: 'Abdul Rahman Al-Sudais',
      nameAr: 'عبد الرحمن السديس',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-abdul-rahman-al-sudais-murattal-hafs-951.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-abdul-rahman-al-sudais-murattal-hafs-951.db',
    ),
    LocalReciterInfo(
      id: 'sudais_alt',
      nameEn: 'Abdur Rahman As-Sudais',
      nameAr: 'عبد الرحمن السديس (رواية)',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-abdur-rahman-as-sudais-recitation.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-abdur-rahman-as-sudais-recitation.db',
    ),
    LocalReciterInfo(
      id: 'muaiqly',
      nameEn: 'Maher Al-Mu\'aiqly',
      nameAr: 'ماهر المعيقلي',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-maher-al-mu-aiqly-murattal-hafs-948.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-maher-al-mu-aiqly-murattal-hafs-948.db',
    ),
    LocalReciterInfo(
      id: 'husary',
      nameEn: 'Mahmoud Khalil Al-Husary',
      nameAr: 'محمود خليل الحصري',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mahmoud-khalil-al-husary-murattal-hafs-957.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-mahmoud-khalil-al-husary-murattal-hafs-957.db',
    ),
    LocalReciterInfo(
      id: 'afasy',
      nameEn: 'Mishari Rashid Al-Afasy',
      nameAr: 'مشاري راشد العفاسي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mishari-rashid-al-afasy-murattal-hafs-953.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-mishari-rashid-al-afasy-murattal-hafs-953.db',
    ),
    LocalReciterInfo(
      id: 'tablawi',
      nameEn: 'Mohamed Al-Tablawi',
      nameAr: 'محمد الطبلاوي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mohamed-al-tablawi-recitation-murattal-hafs-73.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-mohamed-al-tablawi-recitation-murattal-hafs-73.db',
    ),
    LocalReciterInfo(
      id: 'ghamdi',
      nameEn: 'Saad Al-Ghamdi',
      nameAr: 'سعد الغامدي',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-saad-al-ghamdi-murattal-hafs-954.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-saad-al-ghamdi-murattal-hafs-954.db',
    ),
    LocalReciterInfo(
      id: 'shuraim',
      nameEn: 'Saud Al-Shuraim',
      nameAr: 'سعود الشريم',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-saud-al-shuraim-murattal-hafs-960.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-saud-al-shuraim-murattal-hafs-960.db',
    ),
    LocalReciterInfo(
      id: 'dosari',
      nameEn: 'Yasser Al-Dosari',
      nameAr: 'ياسر الدوسري',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-yasser-al-dosari-murattal-hafs-961.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-yasser-al-dosari-murattal-hafs-961.db',
    ),
  ];

  /// Default reciter ID
  static const String defaultReciterId = 'afasy';

  LocalReciterInfo? getReciterById(String id);
  Future<bool> isReciterDownloaded(String reciterId);
  Future<String?> getSavedReciterId();
  Future<void> saveSelectedReciter(String reciterId);
  Future<void> downloadReciter(
    String reciterId, {
    void Function(double)? onProgress,
  });
}
