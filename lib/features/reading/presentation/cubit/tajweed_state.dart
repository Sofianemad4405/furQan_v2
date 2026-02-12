import 'package:equatable/equatable.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_surah.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_ayah.dart';

enum TajweedStatus { initial, loading, loaded, error }

class TajweedState extends Equatable {
  final TajweedStatus status;
  final TajweedSurah? currentSurah;
  final int currentAyahIndex;
  final int? highlightedAyahNumber;
  final TajweedAyah? selectedAyah;
  final double fontSize;
  final String? errorMessage;
  final int initialSurahNumber;
  final int? initialAyahNumber;

  const TajweedState({
    this.status = TajweedStatus.initial,
    this.currentSurah,
    this.currentAyahIndex = 0,
    this.highlightedAyahNumber,
    this.selectedAyah,
    this.fontSize = 26.0,
    this.errorMessage,
    this.initialSurahNumber = 1,
    this.initialAyahNumber,
  });

  TajweedState copyWith({
    TajweedStatus? status,
    TajweedSurah? currentSurah,
    int? currentAyahIndex,
    int? highlightedAyahNumber,
    bool? clearHighlight,
    TajweedAyah? selectedAyah,
    bool? clearSelectedAyah,
    double? fontSize,
    String? errorMessage,
    int? initialSurahNumber,
    int? initialAyahNumber,
  }) {
    return TajweedState(
      status: status ?? this.status,
      currentSurah: currentSurah ?? this.currentSurah,
      currentAyahIndex: currentAyahIndex ?? this.currentAyahIndex,
      highlightedAyahNumber: clearHighlight == true
          ? null
          : (highlightedAyahNumber ?? this.highlightedAyahNumber),
      selectedAyah: clearSelectedAyah == true
          ? null
          : (selectedAyah ?? this.selectedAyah),
      fontSize: fontSize ?? this.fontSize,
      errorMessage: errorMessage ?? this.errorMessage,
      initialSurahNumber: initialSurahNumber ?? this.initialSurahNumber,
      initialAyahNumber: initialAyahNumber ?? this.initialAyahNumber,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentSurah,
        currentAyahIndex,
        highlightedAyahNumber,
        selectedAyah,
        fontSize,
        errorMessage,
        initialSurahNumber,
        initialAyahNumber,
      ];
}
