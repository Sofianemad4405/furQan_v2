import 'package:equatable/equatable.dart';
import 'package:furqan/features/ramadan_admonition/data/models/ramadan_admonition_model.dart';

abstract class AdmonitionState extends Equatable {
  const AdmonitionState();

  @override
  List<Object?> get props => [];
}

class AdmonitionInitial extends AdmonitionState {}

class AdmonitionLoading extends AdmonitionState {}

class AdmonitionLoaded extends AdmonitionState {
  final List<RamadanAdmonition> admonitions;
  final int currentDay;

  const AdmonitionLoaded({
    required this.admonitions,
    required this.currentDay,
  });

  RamadanAdmonition get currentAdmonition =>
      admonitions.firstWhere((a) => a.day == currentDay,
          orElse: () => admonitions.first);

  @override
  List<Object?> get props => [admonitions, currentDay];
}

class AdmonitionError extends AdmonitionState {
  final String message;

  const AdmonitionError({required this.message});

  @override
  List<Object?> get props => [message];
}
