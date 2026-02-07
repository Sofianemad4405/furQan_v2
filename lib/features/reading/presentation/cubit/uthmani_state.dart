import 'package:equatable/equatable.dart';
import 'package:furqan/features/reading/domain/entities/uthmani_surah.dart';
import 'package:furqan/features/reading/domain/entities/uthmani_ayah.dart';

enum UthmaniStatus { initial, loading, loaded, error }

class UthmaniState extends Equatable {
  final UthmaniStatus status;
  final UthmaniSurah? currentSurah;
  final int currentAyahIndex;
  final int? highlightedAyahNumber;
  final UthmaniAyah? selectedAyah;
  final double fontSize;
  final String? errorMessage;
  final int initialSurahNumber;
  final int? initialAyahNumber;

  const UthmaniState({
    this.status = UthmaniStatus.initial,
    this.currentSurah,
    this.currentAyahIndex = 0,
    this.highlightedAyahNumber,
    this.selectedAyah,
    this.fontSize = 26.0,
    this.errorMessage,
    this.initialSurahNumber = 1,
    this.initialAyahNumber,
  });

  UthmaniState copyWith({
    UthmaniStatus? status,
    UthmaniSurah? currentSurah,
    int? currentAyahIndex,
    int? highlightedAyahNumber,
    bool? clearHighlight,
    UthmaniAyah? selectedAyah,
    bool? clearSelectedAyah,
    double? fontSize,
    String? errorMessage,
    int? initialSurahNumber,
    int? initialAyahNumber,
  }) {
    return UthmaniState(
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
