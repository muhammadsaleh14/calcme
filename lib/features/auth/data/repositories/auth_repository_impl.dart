import 'package:calcme/features/auth/data/datasources/auth_firebase_datasource.dart';
import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthFirebaseDataSource _dataSource;

  AuthRepositoryImpl({required AuthFirebaseDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Stream<User?> get user => _dataSource.user;

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      _dataSource.signInWithEmailAndPassword(email: email, password: password);

  @override
  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      _dataSource.createUserWithEmailAndPassword(
          email: email, password: password);

  @override
  Future<void> signOut() => _dataSource.signOut();
}
