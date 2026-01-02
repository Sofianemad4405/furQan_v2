import 'package:equatable/equatable.dart';
import '../../domain/models/tafsir_models.dart';

abstract class TafsirState extends Equatable {
  const TafsirState();

  @override
  List<Object?> get props => [];
}

class TafsirInitial extends TafsirState {}

class TafsirLoading extends TafsirState {}

class TafsirCollectionsLoaded extends TafsirState {
  final List<TafsirCollection> collections;

  const TafsirCollectionsLoaded(this.collections);

  @override
  List<Object?> get props => [collections];
}

class TafsirSurahsLoaded extends TafsirState {
  final TafsirCollection selectedCollection;
  final List<GroupedSurahTafsir> groupedSurahs;

  const TafsirSurahsLoaded(this.selectedCollection, this.groupedSurahs);

  @override
  List<Object?> get props => [selectedCollection, groupedSurahs];
}

class TafsirError extends TafsirState {
  final String message;

  const TafsirError(this.message);

  @override
  List<Object?> get props => [message];
}
