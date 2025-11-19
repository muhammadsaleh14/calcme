// --- File: features/pages/presentation/bloc/all_transactions_event.dart ---

import 'package:equatable/equatable.dart';

abstract class AllTransactionsEvent extends Equatable {
  const AllTransactionsEvent();
  @override
  List<Object?> get props => [];
}

// This event is now more flexible. It can be a simple load,
// or a load that includes a filter.
class LoadAllTransactions extends AllTransactionsEvent {
  // --- ADD THIS OPTIONAL PROPERTY ---
  final String? filterByVariableName;

  const LoadAllTransactions({this.filterByVariableName});

  @override
  List<Object?> get props => [filterByVariableName];
}
