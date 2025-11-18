// --- File: features\notebook\presentation\pages\notebook_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/notebook/presentation/pages/notebook_page_helpers.dart';
import 'package:calcme/features/pages/presentation/pages/all_transactions_page.dart';
import 'package:calcme/features/variables/presentation/pages/variables_page.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/recursive_page_tile.dart';
// Import the new helper file that contains all dialog logic
import '../bloc/notebook_bloc.dart';
import '../bloc/notebook_event.dart';
import '../bloc/notebook_state.dart';

class NotebookPage extends StatelessWidget {
  const NotebookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NotebookBloc>()..add(LoadHierarchy()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Notebook'),
          actions: [
             IconButton(
              icon: const Icon(Icons.history_outlined),
              tooltip: 'All Transactions',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const AllTransactionsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: 'Manage Variables',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const VariablesPage()),
                );
              },
            ),
          ],
        ),
        body: const NotebookView(),
        floatingActionButton: Builder(builder: (context) {
          return FloatingActionButton(
            // This button now calls the helper function to create a ROOT-level topic.
            // No page is passed to rename, and no parentId is passed.
            onPressed: () => showCreateOrRenameDialog(context),
            child: const Icon(Icons.add),
          );
        }),
      ),
    );
  }
}

class NotebookView extends StatelessWidget {
  const NotebookView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotebookBloc, NotebookState>(
      builder: (context, state) {
        if (state.status == NotebookStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.topLevelPages.isEmpty) {
          return const Center(child: Text('No topics yet. Create one!'));
        }

        // The ListView is now clean, just responsible for building the first level.
        return ListView.builder(
          itemCount: state.topLevelPages.length,
          itemBuilder: (context, index) {
            final page = state.topLevelPages[index];
            // Use the recursive widget for each top-level page.
            // It will handle rendering all of its own children.
            return RecursivePageTile(
              page: page,
              childrenMap: state.childrenMap,
              depth: 0, // Start at the top level
            );
          },
        );
      },
    );
  }
}

// The old helper function `_showCreatePageDialog` has been removed from this file.
// Its logic is now handled by the functions inside `notebook_page_helpers.dart`.
