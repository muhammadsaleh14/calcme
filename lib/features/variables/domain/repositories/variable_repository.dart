// --- File: features\variables\domain\repositories\variable_repository.dart ---

import '../entities/variable.dart';

abstract class VariableRepository {
  /// Fetches a variable by its unique name from the data source.
  /// Returns the [Variable] if found, otherwise throws an exception.
  Future<Variable> getVariableByName(String name);

  /// Fetches all variables.
  Future<List<Variable>> getAllVariables();

  /// Creates a new variable if one with the given name doesn't exist,
  /// or updates the value of an existing one.
  Future<void> createOrUpdateVariable(
      {required String name, required double value});

  // ADD THIS METHOD
  /// Deletes a variable by its unique ID.
  Future<void> deleteVariable({required String variableId});
}
