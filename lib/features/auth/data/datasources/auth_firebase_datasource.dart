// --- File: features\auth\data\datasources\auth_firebase_datasource.dart ---

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class AuthFirebaseDataSource {
  Stream<User?> get user;
  Future<void> signInWithEmailAndPassword(
      {required String email, required String password});
  Future<void> createUserWithEmailAndPassword(
      {required String email, required String password});
  Future<void> signInWithGoogle();
  Future<void> sendEmailVerification();
  Future<void> reloadUser();
  Future<void> signOut();
}

class AuthFirebaseDataSourceImpl implements AuthFirebaseDataSource {
  final FirebaseAuth _firebaseAuth;
  final String _webClientId =
      '174599580702-da5r513taat7htp4e58793s1p1pk0i8e.apps.googleusercontent.com';

  AuthFirebaseDataSourceImpl({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Stream<User?> get user => _firebaseAuth.authStateChanges();

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    // 1. Use the static singleton and call the new 'authenticate' method.

    // ignore: unnecessary_nullable_for_final_variable_declarations
    final GoogleSignIn googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(serverClientId: _webClientId);

    final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

    // ignore: unnecessary_null_comparison
    if (googleUser == null) {
      // The user canceled the sign-in
      throw Exception('Google sign-in was cancelled by the user.');
    }

    // 3. Obtain the authentication object from the authenticated user.
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    // 4. Create a Firebase-specific credential.
    // In this modern API, only the idToken is provided in the authentication
    // object, which is all Firebase needs to verify the user's identity.
    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
      accessToken:
          null, // accessToken is not needed for Firebase sign-in and not provided here.
    );

    // 5. Use the credential to authenticate the user with Firebase.
    await _firebaseAuth.signInWithCredential(credential);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      await user.sendEmailVerification();
    } else {
      throw Exception('User not logged in to send verification email.');
    }
  }

  @override
  Future<void> reloadUser() async {
    await _firebaseAuth.currentUser?.reload();
  }

  @override
  Future<void> signOut() async {
    // Also sign out of Google to allow the user to pick a different account next time.
    await GoogleSignIn.instance.signOut();
    await _firebaseAuth.signOut();
  }
}
