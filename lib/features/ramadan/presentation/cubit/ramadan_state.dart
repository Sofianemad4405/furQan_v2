import 'package:equatable/equatable.dart';
import 'package:furqan/features/ramadan/data/models/ramadan_section.dart';

abstract class RamadanState extends Equatable {
  const RamadanState();

  @override
  List<Object?> get props => [];
}

class RamadanInitial extends RamadanState {}

class RamadanLoading extends RamadanState {}

class RamadanLoaded extends RamadanState {
  final List<RamadanCategory> categories;

  const RamadanLoaded({required this.categories});

  @override
  List<Object?> get props => [categories];
}

class RamadanError extends RamadanState {
  final String message;

  const RamadanError({required this.message});

  @override
  List<Object?> get props => [message];
}
