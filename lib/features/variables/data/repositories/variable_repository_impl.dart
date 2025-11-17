// --- File: features\variables\data\repositories\variable_repository_impl.dart ---

import '../../domain/entities/variable.dart';
import '../../domain/repositories/variable_repository.dart';
import '../datasources/variable_firebase_datasource.dart';

class VariableRepositoryImpl implements VariableRepository {
  final VariableFirebaseDataSource dataSource;

  VariableRepositoryImpl({required this.dataSource});

  // ... (existing methods are unchanged)
  @override
  Future<Variable> getVariableByName(String name) async {
    try {
      final variableModel = await dataSource.getVariableByName(name);
      return variableModel;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Variable>> getAllVariables() async {
    final variableModels = await dataSource.getAllVariables();
    return variableModels;
  }

  @override
  Future<void> createOrUpdateVariable(
          {required String name, required double value}) =>
      dataSource.createOrUpdateVariable(name: name, value: value);

  // IMPLEMENT THE NEW METHOD
  @override
  Future<void> deleteVariable({required String variableId}) =>
      dataSource.deleteVariable(variableId: variableId);
}
