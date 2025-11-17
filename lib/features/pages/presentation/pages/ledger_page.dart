// --- File: features\pages\presentation\pages\ledger_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:calcme/features/pages/presentation/widgets/breadcrumb_bar.dart';
import 'package:calcme/features/pages/presentation/widgets/new_transaction_input_card.dart';
import 'package:calcme/features/pages/presentation/widgets/transaction_card.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import '../bloc/ledger_page_state.dart';

class LedgerPage extends StatelessWidget {
  final String pageId;

  const LedgerPage({super.key, required this.pageId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<LedgerPageBloc>()..add(LoadPage(pageId)),
      child: Scaffold(
        appBar: AppBar(
          // The title is now dynamically set to the current page's name
          title: BlocBuilder<LedgerPageBloc, LedgerPageState>(
            builder: (context, state) {
              return Text(state.breadcrumbPath.isNotEmpty
                  ? state.breadcrumbPath.last.name
                  : 'Ledger');
            },
          ),
        ),
        body: const LedgerView(),
      ),
    );
  }
}

class LedgerView extends StatelessWidget {
  const LedgerView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LedgerPageBloc, LedgerPageState>(
      builder: (context, state) {
        if (state.status == LedgerPageStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == LedgerPageStatus.failure) {
          return Center(
            child: Text('Failed to load page: ${state.errorMessage ?? ''}'),
          );
        }

        // The main view is a scrollable column to accommodate all sections
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. The breadcrumb navigation bar at the top
              BreadcrumbBar(path: state.breadcrumbPath),

              // 2. The new "Sub-Topics" section, shown only if children exist
              if (state.childPages.isNotEmpty)
                _SubTopicsSection(childPages: state.childPages),

              // 3. The list of transactions for the current page
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Column(
                  children: [
                    // Map existing transactions to their card widgets
                    ...state.transactions
                        .map((tx) => TransactionCard(transaction: tx)),

                    // The input card for new transactions is always at the bottom
                    const NewTransactionInputCard(),

                    // Add some padding at the very bottom for better scrolling
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A dedicated helper widget to display the list of sub-topics (child pages).
class _SubTopicsSection extends StatelessWidget {
  final List<Page> childPages;

  const _SubTopicsSection({required this.childPages});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Text(
              'Sub-Topics',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54),
            ),
          ),
          // Create a tappable card for each child page
          ...childPages.map((page) {
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.symmetric(vertical: 4.0),
              child: ListTile(
                leading:
                    const Icon(Icons.description_outlined, color: Colors.grey),
                title: Text(page.name),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // Push a new instance of the LedgerPage for the selected child
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LedgerPage(pageId: page.id),
                    ),
                  );
                },
              ),
            );
          }),
          const Divider(height: 24, thickness: 1),
        ],
      ),
    );
  }
}
