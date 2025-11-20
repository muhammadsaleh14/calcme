import 'dart:async';
import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  late final StreamSubscription<User?> _userSubscription;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState.unknown()) {
    _userSubscription = _authRepository.user.listen(
      (user) async {
        // --- ADDED LOGIC ---
        // Reload the user to get the latest emailVerified status
        await _authRepository.reloadUser();
        add(AuthUserChanged(FirebaseAuth.instance.currentUser));
        // ---
      },
    );

    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthSignInWithGoogleRequested>(_onSignInWithGoogleRequested);
    on<AuthSendEmailVerificationRequested>(
        _onSendEmailVerificationRequested); // <-- REGISTER HANDLER
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onSendEmailVerificationRequested(
    AuthSendEmailVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      // The BLoC calls the repository, not the UI.
      await _authRepository.sendEmailVerification();
    } catch (_) {
      // Optionally handle errors, e.g., by emitting a state with an error message
    }
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    emit(event.user != null
        ? AuthState.authenticated(event.user!)
        : const AuthState.unauthenticated());
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    // We don't need to emit a loading state here because the UI will handle it.
    // We wrap this in a try-catch to handle potential errors from Firebase.
    try {
      await _authRepository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
    } catch (_) {
      // In a real app, you would emit a state with a specific error message.
    }
  }

  Future<void> _onSignUpRequested(
      AuthSignUpRequested event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
      // --- ADDED LOGIC ---
      // After successfully creating an account, send the verification email.
      await _authRepository.sendEmailVerification();
      // ---
    } catch (_) {
      // Error handling
    }
  }

// --- NEW HANDLER ---
  Future<void> _onSignInWithGoogleRequested(
      AuthSignInWithGoogleRequested event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.signInWithGoogle();
    } catch (error) {
      print('Error signing in with Google : $error');
      // Handle error, e.g., user canceled
    }
  }

  // ---

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut();
  }

  @override
  Future<void> close() {
    _userSubscription.cancel();
    return super.close();
  }
}
