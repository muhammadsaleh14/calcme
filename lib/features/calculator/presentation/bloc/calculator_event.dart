import 'package:equatable/equatable.dart';

abstract class CalculatorEvent extends Equatable {
  const CalculatorEvent();

  @override
  List<Object> get props => [];
}

// A generic event to add any character/string to the expression.
class AppendToExpression extends CalculatorEvent {
  final String character;
  const AppendToExpression(this.character);
  @override
  List<Object> get props => [character];
}

// An event to clear the entire expression.
class ClearExpression extends CalculatorEvent {}

// An event to delete the last character from the expression.
class DeleteLastCharacter extends CalculatorEvent {}

// The event to trigger the final calculation.
class CalculateExpression extends CalculatorEvent {}

class LoadAllVariables extends CalculatorEvent {}

// Event fired every time the text in the expression field changes.
class ExpressionChanged extends CalculatorEvent {
  final String expression;
  const ExpressionChanged(this.expression);
  @override
  List<Object> get props => [expression];
}

// Event fired when a user selects a variable from the autocomplete bar.
class AutocompleteSuggestionSelected extends CalculatorEvent {
  final String variableName;
  const AutocompleteSuggestionSelected(this.variableName);
  @override
  List<Object> get props => [variableName];
}

// --- ADD THIS NEW EVENT ---
class SaveCalculationToLedger extends CalculatorEvent {
  final String expression;
  final String result;
  final String pageId;

  const SaveCalculationToLedger({
    required this.expression,
    required this.result,
    required this.pageId,
  });

  @override
  List<Object> get props => [expression, result, pageId];
}
