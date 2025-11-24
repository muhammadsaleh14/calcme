// --- File: features\pages\presentation\bloc\ledger_page_event.dart ---

import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:equatable/equatable.dart';

abstract class LedgerPageEvent extends Equatable {
  const LedgerPageEvent();
  @override
  List<Object> get props => [];
}


class AutocompleteSuggestionSelected extends LedgerPageEvent {
  final String variableName;

  const AutocompleteSuggestionSelected(this.variableName);

  @override
  List<Object> get props => [variableName];
}

class LoadPage extends LedgerPageEvent {
  final String pageId;
  const LoadPage(this.pageId);
}

class ExpressionChanged extends LedgerPageEvent {
  final String expression;
  const ExpressionChanged(this.expression);
}

class CommitTransaction extends LedgerPageEvent {}

// ADD THIS NEW EVENT
class LabelChanged extends LedgerPageEvent {
  final String label;
  const LabelChanged(this.label);

  @override
  List<Object> get props => [label];
}

/// Fired when a user adds, updates, or removes a label for a number.
class OperandLabelChanged extends LedgerPageEvent {
  final String uniqueNumberKey;
  final String labelText; // Can be empty to signify removal

  const OperandLabelChanged(
      {required this.uniqueNumberKey, required this.labelText});

  @override
  List<Object> get props => [uniqueNumberKey, labelText];
}

/// Fired when an entire existing transaction needs to be updated.
class UpdateTransaction extends LedgerPageEvent {
  final TransactionObject transaction;

  const UpdateTransaction({required this.transaction});

  @override
  List<Object> get props => [transaction];
}

class ToggleSubTopicExpansion extends LedgerPageEvent {
  final String pageId;

  const ToggleSubTopicExpansion(this.pageId);

  @override
  List<Object> get props => [pageId];
}

class ApplyTemplateToInput extends LedgerPageEvent {
  final String expression;
  final String? label;

  const ApplyTemplateToInput({required this.expression, this.label});

  @override
  List<Object> get props {
    // --- THIS IS THE FIX ---
    // We construct the list and only include the label if it's not null.
    // This guarantees the final list is of type List<Object>, not List<Object?>.
    return [
      expression,
      if (label != null) label!,
    ];
    // ---
  }
}
