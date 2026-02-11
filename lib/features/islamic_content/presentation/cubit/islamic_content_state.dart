import 'package:equatable/equatable.dart';
import 'package:furqan/features/ramadan/data/models/ramadan_section.dart';

abstract class IslamicContentState extends Equatable {
  const IslamicContentState();

  @override
  List<Object?> get props => [];
}

class IslamicContentInitial extends IslamicContentState {}

class IslamicContentLoading extends IslamicContentState {}

class IslamicContentLoaded extends IslamicContentState {
  final List<RamadanCategory> categories;

  const IslamicContentLoaded({required this.categories});

  @override
  List<Object?> get props => [categories];
}

class IslamicContentError extends IslamicContentState {
  final String message;

  const IslamicContentError({required this.message});

  @override
  List<Object?> get props => [message];
}
