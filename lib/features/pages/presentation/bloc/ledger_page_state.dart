// --- File: features\pages\presentation\bloc\ledger_page_state.dart ---

import 'package:equatable/equatable.dart';
import '../../../variables/domain/entities/variable.dart';
import '../../domain/entities/page.dart'; // Import Page
import '../../domain/entities/transaction_object.dart';

enum LedgerPageStatus { initial, loading, success, failure }

class LedgerPageState extends Equatable {
  final LedgerPageStatus status;
  final String? pageId;
   final List<Page> childPages;
  final List<TransactionObject> transactions;
  final List<Variable> availableVariables;
  // ADD THIS PROPERTY
  final List<Page> breadcrumbPath;
  final String currentExpression;
  final String currentLabel;
  final String currentAssignedVariable;
  final Map<String, String> currentOperandLabels;
  final String? faintSuggestionResult;
  final String? errorMessage;

  const LedgerPageState({
    this.status = LedgerPageStatus.initial,
    this.pageId,
     this.childPages = const [],
    this.transactions = const [],
    this.availableVariables = const [],
    // INITIALIZE IT
    this.breadcrumbPath = const [],
    this.currentExpression = '',
    this.currentLabel = '',
    this.currentAssignedVariable = '',
    this.currentOperandLabels = const {},
    this.faintSuggestionResult,
    this.errorMessage,
  });

  LedgerPageState copyWith({
    LedgerPageStatus? status,
    String? pageId,
    List<TransactionObject>? transactions,
    List<Variable>? availableVariables,
    List<Page>? childPages,
    List<Page>? breadcrumbPath,
    String? currentExpression,
    String? currentLabel,
    String? currentAssignedVariable,
    Map<String, String>? currentOperandLabels,
    String? faintSuggestionResult,
    String? errorMessage,
    bool clearFaintSuggestion = false,
  }) {
    return LedgerPageState(
      status: status ?? this.status,
      pageId: pageId ?? this.pageId,
      transactions: transactions ?? this.transactions,
      availableVariables: availableVariables ?? this.availableVariables,
      // ADD THIS
      breadcrumbPath: breadcrumbPath ?? this.breadcrumbPath,
      childPages: childPages ?? this.childPages,
      currentExpression: currentExpression ?? this.currentExpression,
      currentLabel: currentLabel ?? this.currentLabel,
      currentAssignedVariable:
          currentAssignedVariable ?? this.currentAssignedVariable,
      currentOperandLabels: currentOperandLabels ?? this.currentOperandLabels,
      faintSuggestionResult: clearFaintSuggestion
          ? null
          : faintSuggestionResult ?? this.faintSuggestionResult,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        pageId,
        transactions,
        availableVariables,
        breadcrumbPath,
        childPages,
        currentExpression,
        currentLabel,
        currentAssignedVariable,
        currentOperandLabels,
        faintSuggestionResult,
        errorMessage,
      ];
}
