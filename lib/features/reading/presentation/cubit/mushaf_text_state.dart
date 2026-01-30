import 'package:equatable/equatable.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';

enum MushafTextStatus { initial, loading, loaded, error }

/// Reading mode for the Mushaf text view
enum MushafReadingMode { scroll, pages }

class MushafTextState extends Equatable {
  final MushafTextStatus status;
  final List<MushafTextSurah> surahs;
  final MushafTextSurah? currentSurah;
  final MushafTextAyah? selectedAyah;
  final double fontSize;
  final String? errorMessage;
  final int? initialSurahNumber;
  final int? initialAyahNumber;
  final MushafReadingMode readingMode;
  final int currentPage; // For pages mode - which page in the surah
  final int? highlightedAyahNumber; // For temporary highlighting from search

  const MushafTextState({
    this.status = MushafTextStatus.initial,
    this.surahs = const [],
    this.currentSurah,
    this.selectedAyah,
    this.fontSize = 24.0,
    this.errorMessage,
    this.initialSurahNumber,
    this.initialAyahNumber,
    this.readingMode = MushafReadingMode.scroll,
    this.currentPage = 0,
    this.highlightedAyahNumber,
  });

  MushafTextState copyWith({
    MushafTextStatus? status,
    List<MushafTextSurah>? surahs,
    MushafTextSurah? currentSurah,
    MushafTextAyah? selectedAyah,
    bool? clearSelectedAyah,
    double? fontSize,
    String? errorMessage,
    int? initialSurahNumber,
    int? initialAyahNumber,
    MushafReadingMode? readingMode,
    int? currentPage,
    int? highlightedAyahNumber,
    bool clearHighlight = false,
  }) {
    return MushafTextState(
      status: status ?? this.status,
      surahs: surahs ?? this.surahs,
      currentSurah: currentSurah ?? this.currentSurah,
      selectedAyah: clearSelectedAyah == true
          ? null
          : (selectedAyah ?? this.selectedAyah),
      fontSize: fontSize ?? this.fontSize,
      errorMessage: errorMessage ?? this.errorMessage,
      initialSurahNumber: initialSurahNumber ?? this.initialSurahNumber,
      initialAyahNumber: initialAyahNumber ?? this.initialAyahNumber,
      readingMode: readingMode ?? this.readingMode,
      currentPage: currentPage ?? this.currentPage,
      highlightedAyahNumber: clearHighlight
          ? null
          : (highlightedAyahNumber ?? this.highlightedAyahNumber),
    );
  }

  @override
  List<Object?> get props => [
    status,
    surahs,
    currentSurah,
    selectedAyah,
    fontSize,
    errorMessage,
    initialSurahNumber,
    initialAyahNumber,
    readingMode,
    currentPage,
    highlightedAyahNumber,
  ];
}
