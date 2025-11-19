// --- File: features/pages/presentation/pages/filtered_transactions_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_bloc.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_event.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/transaction_card.dart';
import 'ledger_page.dart';

class FilteredTransactionsPage extends StatelessWidget {
  final String variableName;

  const FilteredTransactionsPage({super.key, required this.variableName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AllTransactionsBloc>()
        // Dispatch the event with the filter immediately
        ..add(LoadAllTransactions(filterByVariableName: variableName)),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Usages of "$variableName"'),
        ),
        body: BlocBuilder<AllTransactionsBloc, AllTransactionsState>(
          builder: (context, state) {
            if (state.status == AllTransactionsStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == AllTransactionsStatus.failure) {
              return Center(child: Text('Error: ${state.errorMessage}'));
            }
            // Use the new filteredTransactions getter
            if (state.filteredTransactions.isEmpty) {
              return Center(
                  child: Text('No transactions found using "$variableName".'));
            }

            // Use the new filteredTransactions getter
            final transactions = state.filteredTransactions;
            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final pagePath = state.pagePathsMap[transaction.pageId];

                return TransactionCard(
                  transaction: transaction,
                  pagePath: pagePath,
                  onPageNameTapped: () {
                    if (transaction.pageId != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              LedgerPage(pageId: transaction.pageId!),
                        ),
                      );
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
