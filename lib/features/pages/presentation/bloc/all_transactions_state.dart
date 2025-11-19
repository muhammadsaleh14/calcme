// --- File: features/pages/presentation/bloc/all_transactions_state.dart ---

import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction_object.dart';
import '../../domain/entities/page.dart';

enum AllTransactionsStatus { initial, loading, success, failure }

class AllTransactionsState extends Equatable {
  final AllTransactionsStatus status;
  final List<TransactionObject> transactions;
  final List<Page> pages;
  final String? errorMessage;
  // --- ADD THIS PROPERTY ---
  final String? filterByVariableName;

  const AllTransactionsState({
    this.status = AllTransactionsStatus.initial,
    this.transactions = const [],
    this.pages = const [],
    this.errorMessage,
    // --- INITIALIZE THE NEW PROPERTY ---
    this.filterByVariableName,
  });

  Map<String, String> get pagePathsMap {
    // ... (this getter is unchanged)
    final Map<String, Page> pageById = {for (var page in pages) page.id: page};
    final Map<String, String> paths = {};
    for (final page in pages) {
      final List<String> pathSegments = [];
      Page? currentPage = page;
      while (currentPage != null) {
        pathSegments.insert(0, currentPage.name);
        currentPage = pageById[currentPage.parentPageId];
      }
      paths[page.id] = pathSegments.join('/');
    }
    return paths;
  }

  // --- ADD THIS NEW GETTER FOR FILTERED RESULTS ---
  List<TransactionObject> get filteredTransactions {
    // If no filter is applied, return all transactions.
    if (filterByVariableName == null || filterByVariableName!.isEmpty) {
      return transactions;
    }
    // Otherwise, filter the list.
    return transactions.where((transaction) {
      // A transaction is a match if its context snapshot contains the variable name as a key.
      return transaction.contextSnapshot.containsKey(filterByVariableName);
    }).toList();
  }

  AllTransactionsState copyWith({
    AllTransactionsStatus? status,
    List<TransactionObject>? transactions,
    List<Page>? pages,
    String? errorMessage,
    // --- ADD TO COPYWITH ---
    String? filterByVariableName,
  }) {
    return AllTransactionsState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      pages: pages ?? this.pages,
      errorMessage: errorMessage ?? this.errorMessage,
      // --- ASSIGN IN COPYWITH ---
      filterByVariableName: filterByVariableName ?? this.filterByVariableName,
    );
  }

  @override
  List<Object?> get props =>
      [status, transactions, pages, errorMessage, filterByVariableName];
}
