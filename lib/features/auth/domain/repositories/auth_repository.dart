import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  /// A stream that emits the current user when the auth state changes.
  Stream<User?> get user;

  /// Signs in a user with the given email and password.
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Creates a new user with the given email and password.
  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  });

  // --- NEW METHODS ---
  Future<void> signInWithGoogle();
  Future<void> sendEmailVerification();
  Future<void> reloadUser();
  // ---

  /// Signs the current user out.
  Future<void> signOut();
}
