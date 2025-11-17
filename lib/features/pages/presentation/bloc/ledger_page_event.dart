// --- File: features\pages\presentation\bloc\ledger_page_event.dart ---

import 'package:equatable/equatable.dart';

abstract class LedgerPageEvent extends Equatable {
  const LedgerPageEvent();
  @override
  List<Object> get props => [];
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
