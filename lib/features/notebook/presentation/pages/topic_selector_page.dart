// --- File: features/notebook/presentation/pages/topic_selector_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/notebook/presentation/bloc/notebook_bloc.dart';
import 'package:calcme/features/notebook/presentation/bloc/notebook_event.dart';
import 'package:calcme/features/notebook/presentation/bloc/notebook_state.dart';
import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter_bloc/flutter_bloc.dart';

class TopicSelectorPage extends StatelessWidget {
  const TopicSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NotebookBloc>()..add(LoadHierarchy()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Select a Topic'),
        ),
        body: const _TopicSelectorView(),
      ),
    );
  }
}

class _TopicSelectorView extends StatefulWidget {
  const _TopicSelectorView();

  @override
  State<_TopicSelectorView> createState() => _TopicSelectorViewState();
}

class _TopicSelectorViewState extends State<_TopicSelectorView> {
  // Local state to manage which folders are expanded in this view.
  final Set<String> _expandedIds = {};

  void _toggleExpansion(String pageId) {
    setState(() {
      if (_expandedIds.contains(pageId)) {
        _expandedIds.remove(pageId);
      } else {
        _expandedIds.add(pageId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotebookBloc, NotebookState>(
      builder: (context, state) {
        if (state.status == NotebookStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == NotebookStatus.failure) {
          return Center(child: Text('Error: ${state.errorMessage}'));
        }
        if (state.topLevelPages.isEmpty) {
          return const Center(
              child:
                  Text('No topics found. Create one in the Notebook first.'));
        }

        return ListView.builder(
          itemCount: state.topLevelPages.length,
          itemBuilder: (context, index) {
            final page = state.topLevelPages[index];
            return _SelectableRecursiveTile(
              page: page,
              childrenMap: state.childrenMap,
              depth: 0,
              expandedIds: _expandedIds,
              onToggleExpansion: _toggleExpansion,
            );
          },
        );
      },
    );
  }
}

/// A simplified recursive tile specifically for selection.
class _SelectableRecursiveTile extends StatelessWidget {
  final Page page;
  final Map<String, List<Page>> childrenMap;
  final double depth;
  final Set<String> expandedIds;
  final Function(String) onToggleExpansion;

  const _SelectableRecursiveTile({
    required this.page,
    required this.childrenMap,
    required this.depth,
    required this.expandedIds,
    required this.onToggleExpansion,
  });

  @override
  Widget build(BuildContext context) {
    final children = childrenMap[page.id] ?? [];
    final hasChildren = children.isNotEmpty;
    final isExpanded = expandedIds.contains(page.id);

    return Column(
      children: [
        ListTile(
          contentPadding:
              EdgeInsets.only(left: 16.0 + (depth * 20.0), right: 8.0),
          leading: Icon(
            isExpanded ? Icons.folder_open : Icons.folder,
            color: Colors.blue,
          ),
          title: Text(page.name),
          // The main action: pop the screen and return the ID.
          onTap: () {
            Navigator.of(context).pop(page.id);
          },
          // The trailing button is only for expanding/collapsing.
          trailing: hasChildren
              ? IconButton(
                  icon:
                      Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: () => onToggleExpansion(page.id),
                )
              : null,
        ),
        if (isExpanded && hasChildren)
          Padding(
            padding: const EdgeInsets.only(left: 20.0),
            child: Column(
              children: children.map((childPage) {
                return _SelectableRecursiveTile(
                  page: childPage,
                  childrenMap: childrenMap,
                  depth: depth + 1,
                  expandedIds: expandedIds,
                  onToggleExpansion: onToggleExpansion,
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
