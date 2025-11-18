// --- File: features/pages/presentation/bloc/all_transactions_event.dart ---

import 'package:equatable/equatable.dart';

abstract class AllTransactionsEvent extends Equatable {
  const AllTransactionsEvent();
  @override
  List<Object> get props => [];
}

class LoadAllTransactions extends AllTransactionsEvent {}
