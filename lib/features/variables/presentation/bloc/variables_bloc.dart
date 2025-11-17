// --- File: features\variables\presentation\bloc\variables_bloc.dart ---

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/variable_repository.dart';
import 'variables_event.dart';
import 'variables_state.dart';

class VariablesBloc extends Bloc<VariablesEvent, VariablesState> {
  final VariableRepository _variableRepository;

  VariablesBloc({required VariableRepository variableRepository})
      : _variableRepository = variableRepository,
        super(const VariablesState()) {
    on<LoadVariables>(_onLoadVariables);
    on<AddVariable>(_onAddVariable);
    on<DeleteVariable>(_onDeleteVariable);
  }

  Future<void> _onLoadVariables(
      LoadVariables event, Emitter<VariablesState> emit) async {
    emit(state.copyWith(status: VariablesStatus.loading));
    try {
      final variables = await _variableRepository.getAllVariables();
      emit(state.copyWith(
          status: VariablesStatus.success, variables: variables));
    } catch (e) {
      emit(state.copyWith(
          status: VariablesStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onAddVariable(
      AddVariable event, Emitter<VariablesState> emit) async {
    try {
      await _variableRepository.createOrUpdateVariable(
        name: event.name,
        value: event.value,
      );
      // After adding, refresh the list
      add(LoadVariables());
    } catch (e) {
      // Optionally, emit a specific error state for creation failure
    }
  }

  Future<void> _onDeleteVariable(
      DeleteVariable event, Emitter<VariablesState> emit) async {
    try {
      await _variableRepository.deleteVariable(variableId: event.variableId);
      // After deleting, refresh the list by reloading.
      // A more optimized way is to remove from the state directly,
      // but reloading is simpler and more robust for now.
      add(LoadVariables());
    } catch (e) {
      // Optionally, emit a specific error state for deletion failure
    }
  }
}
