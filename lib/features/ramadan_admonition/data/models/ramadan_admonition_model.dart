import 'package:equatable/equatable.dart';

/// Model representing a single day's Ramadan admonition (موعظة يومية)
class RamadanAdmonition extends Equatable {
  final int day;
  final String titleAr;
  final String titleEn;
  final String verseAr;
  final String verseEn;
  final String verseSource;
  final String hadithAr;
  final String hadithEn;
  final String hadithSource;
  final String explanationAr;
  final String explanationEn;
  final String actionAr;
  final String actionEn;
  final String duaAr;
  final String duaEn;
  final String duaSource;
  final List<String> references;

  const RamadanAdmonition({
    required this.day,
    required this.titleAr,
    required this.titleEn,
    required this.verseAr,
    required this.verseEn,
    required this.verseSource,
    required this.hadithAr,
    required this.hadithEn,
    required this.hadithSource,
    required this.explanationAr,
    required this.explanationEn,
    required this.actionAr,
    required this.actionEn,
    required this.duaAr,
    required this.duaEn,
    required this.duaSource,
    required this.references,
  });

  factory RamadanAdmonition.fromJson(Map<String, dynamic> json) {
    return RamadanAdmonition(
      day: json['day'] as int,
      titleAr: json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      verseAr: json['verse_ar'] as String? ?? '',
      verseEn: json['verse_en'] as String? ?? '',
      verseSource: json['verse_source'] as String? ?? '',
      hadithAr: json['hadith_ar'] as String? ?? '',
      hadithEn: json['hadith_en'] as String? ?? '',
      hadithSource: json['hadith_source'] as String? ?? '',
      explanationAr: json['explanation_ar'] as String? ?? '',
      explanationEn: json['explanation_en'] as String? ?? '',
      actionAr: json['action_ar'] as String? ?? '',
      actionEn: json['action_en'] as String? ?? '',
      duaAr: json['dua_ar'] as String? ?? '',
      duaEn: json['dua_en'] as String? ?? '',
      duaSource: json['dua_source'] as String? ?? '',
      references: (json['references'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// Get the localized title
  String getTitle(bool isArabic) => isArabic ? titleAr : titleEn;

  /// Get the localized verse
  String getVerse(bool isArabic) => isArabic ? verseAr : verseEn;

  /// Get the localized hadith
  String getHadith(bool isArabic) => isArabic ? hadithAr : hadithEn;

  /// Get the localized explanation
  String getExplanation(bool isArabic) =>
      isArabic ? explanationAr : explanationEn;

  /// Get the localized action
  String getAction(bool isArabic) => isArabic ? actionAr : actionEn;

  /// Get the localized dua
  String getDua(bool isArabic) => isArabic ? duaAr : duaEn;

  @override
  List<Object?> get props => [day];
}
