// --- File: features\pages\presentation\bloc\ledger_page_bloc.dart ---

import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:calcme/features/variables/domain/entities/variable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:math_expressions/math_expressions.dart' as math;
import '../../../variables/domain/repositories/variable_repository.dart';
import '../../domain/repositories/page_repository.dart';
import 'ledger_page_event.dart';
import 'ledger_page_state.dart';

class LedgerPageBloc extends Bloc<LedgerPageEvent, LedgerPageState> {
  final PageRepository _pageRepository;
  final VariableRepository _variableRepository;

  LedgerPageBloc({
    required PageRepository pageRepository,
    required VariableRepository variableRepository,
  })  : _pageRepository = pageRepository,
        _variableRepository = variableRepository,
        super(const LedgerPageState()) {
    on<LoadPage>(_onLoadPage);
    on<ExpressionChanged>(_onExpressionChanged);
    on<CommitTransaction>(_onCommitTransaction);
    on<LabelChanged>(_onLabelChanged);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<AutocompleteSuggestionSelected>(_onAutocompleteSuggestionSelected);
    // REMOVED: on<OperandLabelChanged> and on<UpdateTransaction>
  }

  Future<void> _onUpdateTransaction(
      UpdateTransaction event, Emitter<LedgerPageState> emit) async {
    if (state.pageId == null) return;

    try {
      // Call the repository to update the data in Firebase
      await _pageRepository.updateTransaction(
        pageId: state.pageId!,
        transaction: event.transaction,
      );

       for (final label in event.transaction.operandLabels.values) {
        // This check is a small optimization to avoid unnecessary writes
        if (!state.operandLabelSuggestions.contains(label)) {
          await _pageRepository.addOperandLabelSuggestion(label);
        }
      }

      // After the update is successful, reload the page to show the changes
      add(LoadPage(state.pageId!));
    } catch (e) {
      // Optionally, you could emit a state with an error message
      print("Error updating transaction: $e");
    }
  }

  Future<void> _onLoadPage(
      LoadPage event, Emitter<LedgerPageState> emit) async {
    emit(state.copyWith(status: LedgerPageStatus.loading));
    try {
      final transactionsFuture =
          _pageRepository.getTransactionsForPage(event.pageId);
      final variablesFuture = _variableRepository.getAllVariables();
      final childPagesFuture = _pageRepository.getPagesByParentId(event.pageId);
      final suggestionsFuture = _pageRepository.getOperandLabelSuggestions();
      final allPagesFuture = _pageRepository.getAllPages();

      final breadcrumbPath = await _buildBreadcrumbPath(event.pageId);

      final transactions = await transactionsFuture;
      final variables = await variablesFuture;
      final childPages = await childPagesFuture;
      final suggestions = await suggestionsFuture; 
      final allPages = await allPagesFuture; 
      
        final Map<String, List<Page>> childrenMap = {};
      for (final page in allPages) {
        if (page.parentPageId != null) {
          if (!childrenMap.containsKey(page.parentPageId)) {
            childrenMap[page.parentPageId!] = [];
          }
          childrenMap[page.parentPageId!]!.add(page);
        }
      }
      // Optional: Sort the children within the map for consistent ordering
      childrenMap.forEach((_, children) {
        children.sort((a, b) => a.name.compareTo(b.name));
      });

      emit(state.copyWith(
        status: LedgerPageStatus.success,
        pageId: event.pageId,
        transactions: transactions,
        availableVariables: variables,
        breadcrumbPath: breadcrumbPath,
        childPages: childPages,
        childrenMap: childrenMap, 
        operandLabelSuggestions: suggestions,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: LedgerPageStatus.failure, errorMessage: e.toString()));
    }
  }

  void _onLabelChanged(LabelChanged event, Emitter<LedgerPageState> emit) {
    // When the user switches to the label field, clear the suggestions.
    emit(state.copyWith(
      currentLabel: event.label,
      autocompleteSuggestions: [],
    ));
  }

  void _onExpressionChanged(
      ExpressionChanged event, Emitter<LedgerPageState> emit) {
    final expression = event.expression;
    List<Variable> suggestions = [];

    // Find the last word being typed to filter suggestions.
    final lastWord = expression.split(RegExp(r'[\s\+\-\×\÷\=\(\)]')).last;

    // Only show suggestions if the user is typing a word (not a number).
    if (lastWord.isNotEmpty && double.tryParse(lastWord) == null) {
      suggestions = state.availableVariables
          .where((variable) =>
              variable.name.toLowerCase().startsWith(lastWord.toLowerCase()) &&
              variable.name.toLowerCase() != lastWord.toLowerCase())
          .toList();
    }

    // Emit the new expression and the filtered suggestions
    emit(state.copyWith(
      currentExpression: expression,
      autocompleteSuggestions: suggestions,
      clearFaintSuggestion: true,
    ));

    // If suggestions are showing or the field is empty, don't show faint result.
    if (expression.isEmpty || suggestions.isNotEmpty) {
      return;
    }

    // --- The faint result logic remains the same ---
    try {
      String parsableExpression =
          expression.replaceAll('×', '*').replaceAll('÷', '/');

      if (parsableExpression.contains('=')) {
        final parts = parsableExpression.split('=');
        if (parts.length == 2) {
          parsableExpression = parts[1].trim();
        }
      }

      math.ContextModel cm = math.ContextModel();
      for (var variable in state.availableVariables) {
        cm.bindVariableName(variable.name, math.Number(variable.currentValue));
      }
      math.Parser p = math.Parser();
      math.Expression exp = p.parse(parsableExpression);
      double evalResult = exp.evaluate(math.EvaluationType.REAL, cm);

      String resultText = evalResult.toString();
      if (resultText.endsWith('.0')) {
        resultText = resultText.substring(0, resultText.length - 2);
      }

      emit(state.copyWith(faintSuggestionResult: '= $resultText'));
    } catch (e) {
      // Do nothing on error during preview
    }
  }

  void _onAutocompleteSuggestionSelected(
      AutocompleteSuggestionSelected event, Emitter<LedgerPageState> emit) {
    final currentExpression = state.currentExpression;
    if (currentExpression.isEmpty) return;

    // Find the last word being typed.
    final lastWord =
        currentExpression.split(RegExp(r'[\s\+\-\×\÷\=\(\)]')).last;
    if (lastWord.isEmpty) return;

    // Replace the last word with the selected variable and add a space.
    final startIndex = currentExpression.lastIndexOf(lastWord);
    final newExpression =
        '${currentExpression.substring(0, startIndex)}${event.variableName} ';

    // Delegate to the ExpressionChanged event to update the state.
    // This correctly clears the autocomplete suggestions.
    add(ExpressionChanged(newExpression));
  }

  Future<void> _onCommitTransaction(
      CommitTransaction event, Emitter<LedgerPageState> emit) async {
    if (state.currentExpression.isEmpty || state.pageId == null) return;

    try {
      String expressionToCalculate = state.currentExpression;
      String? variableToAssign;

      if (expressionToCalculate.contains('=')) {
        final parts = expressionToCalculate.split('=');
        if (parts.length == 2 && parts[0].trim().isNotEmpty) {
          variableToAssign = parts[0].trim();
          expressionToCalculate = parts[1].trim();
        } else {
          return;
        }
      }

      final parsableExpression =
          expressionToCalculate.replaceAll('×', '*').replaceAll('÷', '/');

      final math.ContextModel cm = math.ContextModel();
      for (var variable in state.availableVariables) {
        cm.bindVariableName(variable.name, math.Number(variable.currentValue));
      }
      final math.Parser p = math.Parser();
      final math.Expression exp = p.parse(parsableExpression);
      final double result = exp.evaluate(math.EvaluationType.REAL, cm);

      final RegExp variableRegex = RegExp(r'[a-zA-Z_][a-zA-Z0-9_]*');
      final varNamesInExpression = variableRegex
          .allMatches(expressionToCalculate)
          .map((m) => m.group(0)!)
          .toSet();

      final Map<String, double> contextSnapshot = {};
      for (var variable in state.availableVariables) {
        if (varNamesInExpression.contains(variable.name)) {
          contextSnapshot[variable.name] = variable.currentValue;
        }
      }

      final newTransaction = TransactionObject(
        id: '',
        expression: state.currentExpression,
        label: state.currentLabel.isEmpty ? null : state.currentLabel,
        result: result,
        assignedVariable: variableToAssign,
        createdAt: Timestamp.now(),
        contextSnapshot: contextSnapshot,
        // operandLabels is now just an empty map.
        operandLabels: const {},
      );

      await _pageRepository.addTransactionToPage(
        pageId: state.pageId!,
        transaction: newTransaction,
      );

      if (variableToAssign != null) {
        await _variableRepository.createOrUpdateVariable(
          name: variableToAssign,
          value: result,
        );
      }

      add(LoadPage(state.pageId!));
      emit(state.copyWith(
        currentExpression: '',
        currentLabel: '',
        clearFaintSuggestion: true,
      ));
    } catch (e) {
      print("Error during transaction commit: $e");
    }
  }

  Future<List<Page>> _buildBreadcrumbPath(String pageId) async {
    final List<Page> path = [];
    String? currentPageId = pageId;
    while (currentPageId != null) {
      final page = await _pageRepository.getPageById(currentPageId);
      path.insert(0, page);
      currentPageId = page.parentPageId;
    }
    return path;
  }
}
