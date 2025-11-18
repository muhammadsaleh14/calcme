// --- File: features\pages\presentation\bloc\ledger_page_bloc.dart ---

import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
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

      final breadcrumbPath = await _buildBreadcrumbPath(event.pageId);

      final transactions = await transactionsFuture;
      final variables = await variablesFuture;
      final childPages = await childPagesFuture;

      emit(state.copyWith(
        status: LedgerPageStatus.success,
        pageId: event.pageId,
        transactions: transactions,
        availableVariables: variables,
        breadcrumbPath: breadcrumbPath,
        childPages: childPages,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: LedgerPageStatus.failure, errorMessage: e.toString()));
    }
  }

  void _onLabelChanged(LabelChanged event, Emitter<LedgerPageState> emit) {
    emit(state.copyWith(currentLabel: event.label));
  }

  void _onExpressionChanged(
      ExpressionChanged event, Emitter<LedgerPageState> emit) {
    final expression = event.expression;
    emit(state.copyWith(
        currentExpression: expression, clearFaintSuggestion: true));
    if (expression.isEmpty) return;

    try {
      String parsableExpression =
          expression.replaceAll('×', '*').replaceAll('÷', '/');

      // Handle potential assignment for preview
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
