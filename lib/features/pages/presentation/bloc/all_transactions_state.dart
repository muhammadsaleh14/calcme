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

  Map<String, String> get pagePathsMap {
    // Create a quick lookup map for pages by their ID for efficient traversal.
    final Map<String, Page> pageById = {for (var page in pages) page.id: page};
    final Map<String, String> paths = {};

    // For each page, traverse up its parental chain to build the path.
    for (final page in pages) {
      final List<String> pathSegments = [];
      Page? currentPage = page;
      while (currentPage != null) {
        // Insert at the beginning to reverse the order (from child to root).
        pathSegments.insert(0, currentPage.name);
        // Move up to the parent.
        currentPage = pageById[currentPage.parentPageId];
      }
      // Join the segments to create a breadcrumb-style string.
      paths[page.id] = pathSegments.join('/');
    }
    return paths;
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
