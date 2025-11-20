// --- File: features/pages/presentation/widgets/grouped_transaction_list_view.dart ---

import 'package:calcme/features/common/utils/date_formatter.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_bloc.dart'; // Import the BLoC
import 'package:calcme/features/pages/presentation/bloc/all_transactions_state.dart';
import 'package:calcme/features/pages/presentation/pages/ledger_page.dart';
import 'package:calcme/features/pages/presentation/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grouped_list/grouped_list.dart';

class GroupedTransactionListView extends StatelessWidget {
  final List<TransactionObject> transactions;

  const GroupedTransactionListView({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    // --- THIS IS THE FIX ---
    // Watch the BLoC itself, and then get the state from it.
    final state = context.watch<AllTransactionsBloc>().state;

    return GroupedListView<TransactionObject, DateTime>(
      elements: transactions,
      // Group by the calendar day (ignoring time)
      groupBy: (transaction) {
        final date = transaction.createdAt.toDate();
        return DateTime(date.year, date.month, date.day);
      },
      // Use DESC order to show most recent dates first
      order: GroupedListOrder.DESC,
      // Make the headers sticky
      stickyHeaderBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Builder for the sticky date headers
      groupSeparatorBuilder: (DateTime groupByValue) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Text(
            formatGroupHeaderDate(groupByValue),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        );
      },
      // Builder for each transaction item in the list
      itemBuilder: (context, transaction) {
        // The state variable now correctly holds the AllTransactionsState
        final pagePath = state.pagePathsMap[transaction.pageId];
        return TransactionCard(
          transaction: transaction,
          pagePath: pagePath,
          onPageNameTapped: () {
            if (transaction.pageId != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LedgerPage(pageId: transaction.pageId!),
                ),
              );
            }
          },
        );
      },
    );
  }
}
