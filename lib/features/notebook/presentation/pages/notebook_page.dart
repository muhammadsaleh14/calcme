// --- File: features\notebook\presentation\pages\notebook_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_event.dart';
import 'package:calcme/features/notebook/presentation/pages/notebook_page_helpers.dart';
import 'package:calcme/features/pages/presentation/pages/all_transactions_page.dart';
import 'package:calcme/features/variables/presentation/pages/variables_page.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/recursive_page_tile.dart';
import '../bloc/notebook_bloc.dart';
import '../bloc/notebook_event.dart';
import '../bloc/notebook_state.dart';

/// The Wrapper Widget.
/// Its sole responsibility is to create and provide the NotebookBloc.
class NotebookPageWrapper extends StatelessWidget {
  const NotebookPageWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NotebookBloc>()..add(LoadHierarchy()),
      child: const NotebookPage(),
    );
  }
}

/// The UI Widget.
/// It assumes a NotebookBloc has already been provided by an ancestor.
class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  bool _isSearchActive = false;
  final _searchController = TextEditingController();

  // We can now safely get the BLoC instance in initState, because the
  // BlocProvider is guaranteed to be in the parent Wrapper widget.
  late final NotebookBloc _notebookBloc;

  @override
  void initState() {
    super.initState();
    _notebookBloc = context.read<NotebookBloc>();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    // Now we can just use the cached instance variable.
    _notebookBloc.add(SearchTopics(_searchController.text));
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  AppBar _buildDefaultAppBar(BuildContext context) {
    return AppBar(
      title: const Text('My Notebook'),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Search Topics',
          onPressed: () {
            setState(() {
              _isSearchActive = true;
            });
          },
        ),
        IconButton(
          icon: const Icon(Icons.history_outlined),
          tooltip: 'All Transactions',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AllTransactionsPage()),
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
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Sign Out',
          onPressed: () {
            context.read<AuthBloc>().add(AuthSignOutRequested());
          },
        ),
      ],
    );
  }

  AppBar _buildSearchAppBar(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          setState(() {
            _isSearchActive = false;
            // The listener will automatically dispatch the empty search query when cleared.
            _searchController.clear();
          });
        },
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Search topics...',
          border: InputBorder.none,
        ),
        style: const TextStyle(fontSize: 18),
        cursorColor: Colors.white,
      ),
      actions: [
        // Conditionally show the clear button if there is text.
        if (_searchController.text.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            tooltip: 'Clear Text',
            onPressed: () {
              _searchController.clear();
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // A ValueListenableBuilder is an efficient way to rebuild just the
    // AppBar's clear button when the text changes, without rebuilding the whole page.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, _, child) {
        return Scaffold(
          appBar: _isSearchActive
              ? _buildSearchAppBar(context)
              : _buildDefaultAppBar(context),
          body: const NotebookView(),
          floatingActionButton: FloatingActionButton(
            onPressed: () => showCreateOrRenameDialog(context),
            child: const Icon(Icons.add),
          ),
        );
      },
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
        if (state.searchQuery.isNotEmpty &&
            state.filteredTopLevelPages.isEmpty) {
          return Center(child: Text('No results for "${state.searchQuery}"'));
        }
        if (state.topLevelPages.isEmpty) {
          return const Center(child: Text('No topics yet. Create one!'));
        }
        return ListView.builder(
          itemCount: state.filteredTopLevelPages.length,
          itemBuilder: (context, index) {
            final page = state.filteredTopLevelPages[index];
            return RecursivePageTile(
              page: page,
              childrenMap: state.filteredChildrenMap,
              depth: 0,
              expandedPageIds: state.expandedPageIds,
              onToggleExpansion: (pageId) {
                context.read<NotebookBloc>().add(TogglePageExpansion(pageId));
              },
            );
          },
        );
      },
    );
  }
}
