// --- File: features/notebook/presentation/widgets/recursive_page_tile.dart ---

import 'package:calcme/features/notebook/presentation/bloc/notebook_bloc.dart';
import 'package:calcme/features/notebook/presentation/bloc/notebook_event.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter_bloc/flutter_bloc.dart'; // <-- IMPORT BLOC
import '../../../pages/domain/entities/page.dart';
import '../../../pages/presentation/pages/ledger_page.dart';
import '../pages/notebook_page_helpers.dart';

class RecursivePageTile extends StatefulWidget {
  final Page page;
  final Map<String, List<Page>> childrenMap;
  final double depth;

  const RecursivePageTile({
    super.key,
    required this.page,
    required this.childrenMap,
    this.depth = 0,
  });

  @override
  State<RecursivePageTile> createState() => _RecursivePageTileState();
}

class _RecursivePageTileState extends State<RecursivePageTile>
    with SingleTickerProviderStateMixin {
  // --- REMOVE local state management for expansion ---
  // bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --- REMOVE the old toggle method ---
  // void _toggleExpanded() { ... }

  @override
  Widget build(BuildContext context) {
    final children = widget.childrenMap[widget.page.id] ?? [];
    final hasChildren = children.isNotEmpty;
    final indentSize = widget.depth * 24.0;

    // --- NEW LOGIC: Read the expansion state directly from the BLoC ---
    final isExpanded = context
        .watch<NotebookBloc>()
        .state
        .expandedPageIds
        .contains(widget.page.id);

    // --- NEW LOGIC: Trigger animation based on the state from the BLoC ---
    if (isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(width: indentSize),
              if (widget.depth > 0)
                Container(
                  height: 56,
                  width: 24,
                  alignment: Alignment.center,
                  child: const VerticalDivider(
                    thickness: 1.5,
                  ),
                ),
              Expanded(
                child: Card(
                  margin: const EdgeInsets.symmetric(vertical: 4.0),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LedgerPage(pageId: widget.page.id),
                        ),
                      );
                    },
                    child: ListTile(
                      // Use the new `isExpanded` variable
                      leading: Icon(
                        isExpanded
                            ? Icons.folder_open_outlined
                            : Icons.folder_outlined,
                        color: Colors.blue,
                      ),
                      title: Text(widget.page.name,
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasChildren)
                            Chip(
                              label: Text(children.length.toString()),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              backgroundColor: Colors.blue.shade50,
                            ),
                          if (hasChildren)
                            IconButton(
                              icon: RotationTransition(
                                turns: Tween(begin: 0.0, end: 0.25)
                                    .animate(_controller),
                                child: const Icon(Icons.chevron_right),
                              ),
                              // --- UPDATE onPressed to dispatch the BLoC event ---
                              onPressed: () {
                                context.read<NotebookBloc>().add(
                                      TogglePageExpansion(widget.page.id),
                                    );
                              },
                            ),
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            onPressed: () =>
                                showPageActionsMenu(context, widget.page),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (hasChildren)
            SizeTransition(
              sizeFactor: _animation,
              axisAlignment: -1.0,
              child: Column(
                children: children.map((childPage) {
                  return RecursivePageTile(
                    page: childPage,
                    childrenMap: widget.childrenMap,
                    depth: widget.depth + 1,
                  );
                }).toList(),
              ),
            )
        ],
      ),
    );
  }
}
