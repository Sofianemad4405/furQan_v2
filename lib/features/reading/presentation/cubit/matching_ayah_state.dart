import 'package:equatable/equatable.dart';
import 'package:furqan/features/reading/domain/entities/similar_ayah_model.dart';

class MatchingAyahState with EquatableMixin {
  @override
  List<Object?> get props => [];
}

class MatchingAyahInitial extends MatchingAyahState {}

class MatchingAyahLoading extends MatchingAyahState {}

class MatchingAyahLoaded extends MatchingAyahState {
  final List<SimilarAyahDisplayModel> matches;
  MatchingAyahLoaded(this.matches);

  @override
  List<Object?> get props => [matches];
}

class MatchingAyahEmpty extends MatchingAyahState {}

class MatchingAyahError extends MatchingAyahState {
  final String message;
  MatchingAyahError(this.message);

  @override
  List<Object?> get props => [message];
}

class SimilarAyahDisplayModel {
  final SimilarAyahModel matchModel;
  final String surahName;
  final String ayahText;
  final int surahNumber;
  final int ayahNumber;

  SimilarAyahDisplayModel({
    required this.matchModel,
    required this.surahName,
    required this.ayahText,
    required this.surahNumber,
    required this.ayahNumber,
  });
}
