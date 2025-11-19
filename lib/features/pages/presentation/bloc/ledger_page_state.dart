// --- File: features/pages/presentation/bloc/ledger_page_state.dart ---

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
  final List<Variable> autocompleteSuggestions;
  final List<Page> breadcrumbPath;
  final List<Page> childPages;
  final Map<String, List<Page>> childrenMap;
  final String currentExpression;
  final String currentLabel;
  final Map<String, String> currentOperandLabels;
  final String? faintSuggestionResult;
  final String? errorMessage;
  final List<String> operandLabelSuggestions;
  final Set<String> expandedSubTopicIds;

  const LedgerPageState({
    this.status = LedgerPageStatus.initial,
    this.pageId,
    this.transactions = const [],
    this.availableVariables = const [],
    this.autocompleteSuggestions = const [],
    this.breadcrumbPath = const [],
    this.childPages = const [],
    this.childrenMap = const {},
    this.currentExpression = '',
    this.currentLabel = '',
    this.currentOperandLabels = const {},
    this.faintSuggestionResult,
    this.errorMessage,
    this.operandLabelSuggestions = const [],
     this.expandedSubTopicIds = const {},
  });

  LedgerPageState copyWith({

    LedgerPageStatus? status,
     Set<String>? expandedSubTopicIds,
    String? pageId,
    List<TransactionObject>? transactions,
    List<Variable>? availableVariables,
    List<Variable>? autocompleteSuggestions,
    List<Page>? breadcrumbPath,
    List<Page>? childPages,
    Map<String, List<Page>>? childrenMap,
    String? currentExpression,
    String? currentLabel,
    Map<String, String>? currentOperandLabels,
    String? faintSuggestionResult,
    String? errorMessage,
    bool clearFaintSuggestion = false,
    // --- ADD THIS PARAMETER ---
    bool clearError = false,
    List<String>? operandLabelSuggestions,
    
  }) {
    return LedgerPageState(
      status: status ?? this.status,
      pageId: pageId ?? this.pageId,
      expandedSubTopicIds: expandedSubTopicIds ?? this.expandedSubTopicIds,
      transactions: transactions ?? this.transactions,
      availableVariables: availableVariables ?? this.availableVariables,
      autocompleteSuggestions:
          autocompleteSuggestions ?? this.autocompleteSuggestions,
      breadcrumbPath: breadcrumbPath ?? this.breadcrumbPath,
      childPages: childPages ?? this.childPages,
      childrenMap: childrenMap ?? this.childrenMap,
      currentExpression: currentExpression ?? this.currentExpression,
      currentLabel: currentLabel ?? this.currentLabel,
      currentOperandLabels: currentOperandLabels ?? this.currentOperandLabels,
      faintSuggestionResult: clearFaintSuggestion
          ? null
          : faintSuggestionResult ?? this.faintSuggestionResult,
      // --- UPDATE THIS LOGIC ---
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      operandLabelSuggestions:
          operandLabelSuggestions ?? this.operandLabelSuggestions,
    );
  }

  @override
  List<Object?> get props => [
        status,
        pageId,
         expandedSubTopicIds,
        transactions,
        availableVariables,
        autocompleteSuggestions,
        breadcrumbPath,
        childPages,
        childrenMap,
        currentExpression,
        currentLabel,
        currentOperandLabels,
        faintSuggestionResult,
        errorMessage,
        operandLabelSuggestions,
      ];
}
