import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_booking/bloc/auth/auth_event.dart';
import 'package:hotel_booking/bloc/auth/auth_state.dart';
import 'package:hotel_booking/repositories/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription? _authStateSubscription;

  AuthBloc({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(const AuthState.initial()) {
    
    // Register event handlers
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignInRequested>(_onSignInRequested);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<SignOutRequested>(_onSignOutRequested);

    // Listen to auth state changes
    _authStateSubscription = _authRepository.authStateChanges.listen(
      (user) {
        if (user != null) {
          emit(AuthState.authenticated(user));
        } else {
          emit(const AuthState.unauthenticated());
        }
      },
    );
  }

  // Check initial auth state
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = _authRepository.currentUser;
    if (user != null) {
      emit(AuthState.authenticated(user));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  // ✅ FIXED: Handle Sign Up (matches repository method name)
  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      // ✅ Changed from signUpWithEmailAndPassword to signUp
      await _authRepository.signUp(
        email: event.email,
        password: event.password,
      );
      // State will be updated by the auth state listener
    } catch (e) {
      emit(AuthState.error(e.toString()));
      // Return to unauthenticated state after showing error
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const AuthState.unauthenticated());
    }
  }

  // ✅ FIXED: Handle Sign In (matches repository method name)
  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      // ✅ Changed from signInWithEmailAndPassword to signIn
      await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      // State will be updated by the auth state listener
    } catch (e) {
      emit(AuthState.error(e.toString()));
      // Return to unauthenticated state after showing error
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const AuthState.unauthenticated());
    }
  }

  // ✅ Handle Google Sign In
  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      await _authRepository.signInWithGoogle();
      // State will be updated by the auth state listener
    } catch (e) {
      emit(AuthState.error(e.toString()));
      // Return to unauthenticated state after showing error
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const AuthState.unauthenticated());
    }
  }

  // ✅ Handle Sign Out
  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      await _authRepository.signOut();
      // State will be updated by the auth state listener
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
