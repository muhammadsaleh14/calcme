// --- File: features\variables\presentation\bloc\variables_state.dart ---

import 'package:equatable/equatable.dart';
import '../../domain/entities/variable.dart';

enum VariablesStatus { initial, loading, success, failure }

class VariablesState extends Equatable {
  final VariablesStatus status;
  final List<Variable> variables;
  final String? errorMessage;

  const VariablesState({
    this.status = VariablesStatus.initial,
    this.variables = const [],
    this.errorMessage,
  });

  VariablesState copyWith({
    VariablesStatus? status,
    List<Variable>? variables,
    String? errorMessage,
  }) {
    return VariablesState(
      status: status ?? this.status,
      variables: variables ?? this.variables,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, variables, errorMessage];
}
