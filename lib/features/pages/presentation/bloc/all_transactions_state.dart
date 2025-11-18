// --- File: features/pages/presentation/bloc/all_transactions_state.dart ---

import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction_object.dart';
import '../../domain/entities/page.dart';

enum AllTransactionsStatus { initial, loading, success, failure }

class AllTransactionsState extends Equatable {
  final AllTransactionsStatus status;
  final List<TransactionObject> transactions;
  final List<Page> pages; // We'll fetch pages to get their names
  final String? errorMessage;

  const AllTransactionsState({
    this.status = AllTransactionsStatus.initial,
    this.transactions = const [],
    this.pages = const [],
    this.errorMessage,
  });

  // Helper getter to create a quick lookup map of page IDs to names
  Map<String, String> get pageNamesMap {
    return {for (var page in pages) page.id: page.name};
  }

  AllTransactionsState copyWith({
    AllTransactionsStatus? status,
    List<TransactionObject>? transactions,
    List<Page>? pages,
    String? errorMessage,
  }) {
    return AllTransactionsState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      pages: pages ?? this.pages,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, transactions, pages, errorMessage];
}
