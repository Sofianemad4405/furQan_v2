part of 'mosque_cubit.dart';

abstract class MosqueState {}

class MosqueInitial extends MosqueState {}

class MosqueLoading extends MosqueState {}

class MosqueLoaded extends MosqueState {
  final List<Mosque> mosques;
  final double userLat;
  final double userLon;

  MosqueLoaded(this.mosques, this.userLat, this.userLon);
}

class MosqueError extends MosqueState {
  final String message;
  final bool isPermissionError;

  MosqueError(this.message, {this.isPermissionError = false});
}
