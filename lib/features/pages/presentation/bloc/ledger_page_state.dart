// --- File: features\pages\presentation\bloc\ledger_page_state.dart ---

import 'package:equatable/equatable.dart';
import '../../../variables/domain/entities/variable.dart';
import '../../domain/entities/page.dart';
import '../../domain/entities/transaction_object.dart';

enum LedgerPageStatus { initial, loading, success, failure }

class LedgerPageState extends Equatable {
  final LedgerPageStatus status;
  final String? pageId;
  final List<TransactionObject> transactions;
  final List<Variable> availableVariables;
  final List<Page> breadcrumbPath;
  final List<Page> childPages;
  final String currentExpression;
  final String currentLabel;
  // THIS IS THE NEW PROPERTY FOR MANAGING LABELS IN REAL-TIME
  final Map<String, String> currentOperandLabels;
  final String? faintSuggestionResult;
  final String? errorMessage;

  const LedgerPageState({
    this.status = LedgerPageStatus.initial,
    this.pageId,
    this.transactions = const [],
    this.availableVariables = const [],
    this.breadcrumbPath = const [],
    this.childPages = const [],
    this.currentExpression = '',
    this.currentLabel = '',
    // INITIALIZE IT
    this.currentOperandLabels = const {},
    this.faintSuggestionResult,
    this.errorMessage,
  });

  LedgerPageState copyWith({
    LedgerPageStatus? status,
    String? pageId,
    List<TransactionObject>? transactions,
    List<Variable>? availableVariables,
    List<Page>? breadcrumbPath,
    List<Page>? childPages,
    String? currentExpression,
    String? currentLabel,
    // ADD TO COPYWITH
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
      breadcrumbPath: breadcrumbPath ?? this.breadcrumbPath,
      childPages: childPages ?? this.childPages,
      currentExpression: currentExpression ?? this.currentExpression,
      currentLabel: currentLabel ?? this.currentLabel,
      // ADD TO COPYWITH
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
        // ADD TO PROPS
        currentOperandLabels,
        faintSuggestionResult,
        errorMessage,
      ];
}
