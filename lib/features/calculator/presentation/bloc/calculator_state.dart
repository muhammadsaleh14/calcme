import 'package:equatable/equatable.dart';
import '../../../variables/domain/entities/variable.dart'; // <-- IMPORT THIS

class CalculatorState extends Equatable {
  final String expression;
  final String? result;
  final String? error;
  final List<Variable> allVariables; // <-- ADD THIS
  final List<Variable> autocompleteSuggestions; // <-- ADD THIS

  const CalculatorState({
    this.expression = '',
    this.result,
    this.error,
    this.allVariables = const [], // <-- INITIALIZE
    this.autocompleteSuggestions = const [], // <-- INITIALIZE
  });

  // ... Update copyWith to include the new fields
  CalculatorState copyWith({
    String? expression,
    String? result,
    String? error,
    List<Variable>? allVariables,
    List<Variable>? autocompleteSuggestions,
    bool clearResult = false,
    bool clearError = false,
  }) {
    return CalculatorState(
      expression: expression ?? this.expression,
      result: clearResult ? null : result ?? this.result,
      error: clearError ? null : error ?? this.error,
      allVariables: allVariables ?? this.allVariables,
      autocompleteSuggestions:
          autocompleteSuggestions ?? this.autocompleteSuggestions,
    );
  }

  @override
  List<Object?> get props =>
      [expression, result, error, allVariables, autocompleteSuggestions];
}
