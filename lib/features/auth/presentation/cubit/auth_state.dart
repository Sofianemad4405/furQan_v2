part of 'auth_cubit.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

final class AuthInitial extends AuthState {}

/// Sign In / Sign Up states (Generic now if needed for flow)
final class AuthLoading extends AuthState {}

final class AuthSuccess extends AuthState {}

final class AuthError extends AuthState {
  final String error;
  const AuthError(this.error);
}

/// Delete account states
final class DeleteAccountLoading extends AuthState {}

final class DeleteAccountSuccess extends AuthState {}

final class DeleteAccountError extends AuthState {
  final String error;
  const DeleteAccountError(this.error);
}
