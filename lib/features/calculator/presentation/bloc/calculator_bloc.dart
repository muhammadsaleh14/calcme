import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:calcme/features/pages/domain/repositories/page_repository.dart';
import 'package:calcme/features/variables/domain/entities/variable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:math_expressions/math_expressions.dart' as math;
import '../../../variables/domain/repositories/variable_repository.dart';
import 'calculator_event.dart';
import 'calculator_state.dart';

class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  final VariableRepository variableRepository;
  final PageRepository pageRepository;

  CalculatorBloc(
      {required this.variableRepository, required this.pageRepository})
      : super(const CalculatorState()) {
    on<AppendToExpression>(_onAppendToExpression);
    on<DeleteLastCharacter>(_onDeleteLastCharacter);
    on<ClearExpression>(_onClearExpression);
    on<CalculateExpression>(_onCalculateExpression);
    on<LoadAllVariables>(_onLoadAllVariables); // <-- ADD
    on<ExpressionChanged>(_onExpressionChanged);
    on<AutocompleteSuggestionSelected>(_onAutocompleteSuggestionSelected);
    on<SaveCalculationToLedger>(_onSaveCalculationToLedger);
  }

  Future<void> _onSaveCalculationToLedger(
      SaveCalculationToLedger event, Emitter<CalculatorState> emit) async {
    try {
      final resultValue = double.tryParse(event.result);
      if (resultValue == null) {
        throw Exception("Invalid result format");
      }

      final newTransaction = TransactionObject(
        id: '', // Firestore generates this
        expression: event.expression,
        result: resultValue,
        label: 'From Calculator', // Default label
        createdAt: Timestamp.now(),
        contextSnapshot: const {}, // No context from simple calculator
        operandLabels: const {},
      );

      await pageRepository.addTransactionToPage(
        pageId: event.pageId,
        transaction: newTransaction,
      );

      emit(state.copyWith(successMessage: 'Saved to Notebook!'));
    } catch (e) {
      emit(state.copyWith(error: 'Failed to save calculation.'));
    }
  }

  void _onAutocompleteSuggestionSelected(
      AutocompleteSuggestionSelected event, Emitter<CalculatorState> emit) {
    final currentExpression = state.expression;
    if (currentExpression.isEmpty) return;

    // Find the last word being typed.
    final lastWord = currentExpression.split(RegExp(r'[\s\+\-\×\÷\(\)]')).last;
    if (lastWord.isEmpty) return;

    // Find where the last word starts and replace it with the selected variable.
    final startIndex = currentExpression.lastIndexOf(lastWord);
    final newExpression =
        '${currentExpression.substring(0, startIndex)}${event.variableName} ';

    // Delegate to the ExpressionChanged event to update the state
    // and correctly handle the new autocomplete suggestions.
    add(ExpressionChanged(newExpression));
  }

  Future<void> _onLoadAllVariables(
      LoadAllVariables event, Emitter<CalculatorState> emit) async {
    try {
      final variables = await variableRepository.getAllVariables();
      emit(state.copyWith(allVariables: variables));
    } catch (e) {
      // Handle error if needed
    }
  }

  void _onExpressionChanged(
      ExpressionChanged event, Emitter<CalculatorState> emit) {
    final expression = event.expression;
    List<Variable> suggestions = [];

    // Simple autocomplete logic: find the last word being typed
    final lastWord = expression.split(RegExp(r'[\s\+\-\×\÷\(\)]')).last;

    if (lastWord.isNotEmpty) {
      suggestions = state.allVariables
          .where((variable) =>
              variable.name.toLowerCase().startsWith(lastWord.toLowerCase()) &&
              variable.name.toLowerCase() != lastWord.toLowerCase())
          .toList();
    }

    emit(state.copyWith(
      expression: expression,
      autocompleteSuggestions: suggestions,
      clearError: true,
      clearResult: true,
      clearSuccessMessage: true,
    ));
  }

  // Modify other handlers to update expression via ExpressionChanged
  void _onAppendToExpression(
      AppendToExpression event, Emitter<CalculatorState> emit) {
    final newExpression = state.expression + event.character;
    // Instead of emitting directly, we delegate to the changed handler
    // to ensure autocomplete logic runs
    add(ExpressionChanged(newExpression));
  }

  void _onDeleteLastCharacter(
      DeleteLastCharacter event, Emitter<CalculatorState> emit) {
    if (state.expression.isNotEmpty) {
      final newExpression =
          state.expression.substring(0, state.expression.length - 1);
      add(ExpressionChanged(newExpression));
    }
  }

  void _onClearExpression(
      ClearExpression event, Emitter<CalculatorState> emit) {
    emit(const CalculatorState());
  }

  Future<void> _onCalculateExpression(
      CalculateExpression event, Emitter<CalculatorState> emit) async {
    if (state.expression.isEmpty) return;

    try {
      // 1. Find all variable names in the expression string (e.g., "cash", "rent").
      final RegExp variableRegex = RegExp(r'[a-zA-Z_][a-zA-Z0-9_]*');
      final Iterable<RegExpMatch> matches =
          variableRegex.allMatches(state.expression);
      final Set<String> variableNames = matches.map((m) => m.group(0)!).toSet();

      // 2. Fetch the value for each unique variable from Firestore.
      final Map<String, dynamic> variablesContext = {};
      for (final name in variableNames) {
        final variable = await variableRepository.getVariableByName(name);
        variablesContext[name] = variable.currentValue;
      }

      // 3. Prepare the expression for the evaluator (e.g., replace '×' with '*').
      String parsableExpression =
          state.expression.replaceAll('×', '*').replaceAll('÷', '/');

      // 4. Use the math_expressions library to evaluate the result.
      math.Parser p = math.Parser();
      math.Expression exp = p.parse(parsableExpression);
      math.ContextModel cm = math.ContextModel();
      variablesContext.forEach((name, value) {
        cm.bindVariableName(name, math.Number(value));
      });
      double evalResult = exp.evaluate(math.EvaluationType.REAL, cm);

      // Format the result to remove '.0' for whole numbers
      String resultText = evalResult.toString();
      if (resultText.endsWith('.0')) {
        resultText = resultText.substring(0, resultText.length - 2);
      }

      // 5. Emit a new state with the successful result.
      emit(state.copyWith(result: resultText, clearError: true));
    } catch (e) {
      // If anything fails (variable not found, syntax error), emit an error state.
      emit(state.copyWith(
          error: e.toString().replaceFirst("Exception: ", ""),
          clearResult: true,
          clearSuccessMessage: true));
    }
  }
}
