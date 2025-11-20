import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/variable.dart';
import '../../domain/repositories/variable_repository.dart';
import '../datasources/variable_firebase_datasource.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VariableRepositoryImpl implements VariableRepository {
  final VariableFirebaseDataSource dataSource;
  final AuthRepository authRepository;

  VariableRepositoryImpl(
      {required this.dataSource, required this.authRepository});

  String _getUserId() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception(
          'User is not authenticated. Cannot perform data operations.');
    }
    return user.uid;
  }

  @override
  Future<Variable> getVariableByName(String name) =>
      dataSource.getVariableByName(userId: _getUserId(), name: name);

  @override
  Future<List<Variable>> getAllVariables() =>
      dataSource.getAllVariables(userId: _getUserId());

  @override
  Future<void> createOrUpdateVariable(
          {required String name, required double value}) =>
      dataSource.createOrUpdateVariable(
          userId: _getUserId(), name: name, value: value);

  @override
  Future<void> deleteVariable({required String variableId}) =>
      dataSource.deleteVariable(userId: _getUserId(), variableId: variableId);
}
