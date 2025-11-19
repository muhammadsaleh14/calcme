import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_bloc.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_event.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/transaction_card.dart';
import 'ledger_page.dart';

class AllTransactionsPage extends StatelessWidget {
  const AllTransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<AllTransactionsBloc>()..add(LoadAllTransactions()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Transactions'),
        ),
        body: BlocBuilder<AllTransactionsBloc, AllTransactionsState>(
          builder: (context, state) {
            if (state.status == AllTransactionsStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == AllTransactionsStatus.failure) {
              return Center(child: Text('Error: ${state.errorMessage}'));
            }
            if (state.transactions.isEmpty) {
              return const Center(child: Text('No transactions found.'));
            }

            return ListView.builder(
              itemCount: state.transactions.length,
              itemBuilder: (context, index) {
                final transaction = state.transactions[index];
                // Look up the full page path from the new map in the state
                final pagePath = state.pagePathsMap[transaction.pageId];

                return TransactionCard(
                  transaction: transaction,
                  // Pass the full path to the card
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
