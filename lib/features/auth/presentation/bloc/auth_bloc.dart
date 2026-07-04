import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/presence_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, SynclyAuthState> {
  final AuthRepository _authRepository;
  final PresenceService _presence;

  AuthBloc(this._authRepository, this._presence) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
  }

  // Task 6 — Session persistence + Task 23 (restore presence on re-open)
  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<SynclyAuthState> emit,
  ) async {
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        await _presence.initialize(user.id); // Task 23
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<SynclyAuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      await _presence.initialize(user.id); // Task 23
      emit(Authenticated(user));
    } on SynclyAuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<SynclyAuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signUp(
        email: event.email,
        password: event.password,
      );
      await _presence.initialize(user.id); // Task 23
      emit(Authenticated(user));
    } on SynclyAuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Something went wrong. Please try again.'));
    }
  }

  // Task 24 — set offline before signing out
  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<SynclyAuthState> emit,
  ) async {
    await _presence.dispose(); // set is_online = false, remove observer
    try {
      await _authRepository.signOut();
    } catch (_) {}
    emit(Unauthenticated());
  }
}
