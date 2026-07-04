part of 'auth_bloc.dart';

// Renamed to SynclyAuthState to avoid conflict with
// supabase_flutter's exported AuthState type.
abstract class SynclyAuthState extends Equatable {
  const SynclyAuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends SynclyAuthState {}

class AuthLoading extends SynclyAuthState {}

class Authenticated extends SynclyAuthState {
  final AuthUser user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends SynclyAuthState {}

class AuthError extends SynclyAuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
