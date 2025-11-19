// --- File: features/notebook/presentation/widgets/recursive_page_tile.dart ---

// REMOVE the NotebookBloc imports, we don't need them here anymore.
// import 'package:calcme/features/notebook/presentation/bloc/notebook_bloc.dart';
// import 'package:calcme/features/notebook/presentation/bloc/notebook_event.dart';
import 'package:flutter/material.dart' hide Page;
// We still need the Bloc package for BlocProvider.value if we were using it, but we can remove context.watch
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../pages/domain/entities/page.dart';
import '../../../pages/presentation/pages/ledger_page.dart';
import '../pages/notebook_page_helpers.dart';

class RecursivePageTile extends StatefulWidget {
  final Page page;
  final Map<String, List<Page>> childrenMap;
  final double depth;
  // --- ADD THESE NEW PARAMETERS ---
  final Set<String> expandedPageIds;
  final Function(String pageId) onToggleExpansion;

  const RecursivePageTile({
    super.key,
    required this.page,
    required this.childrenMap,
    this.depth = 0,
    // --- ADD TO CONSTRUCTOR ---
    required this.expandedPageIds,
    required this.onToggleExpansion,
  });

  @override
  State<RecursivePageTile> createState() => _RecursivePageTileState();
}

class _RecursivePageTileState extends State<RecursivePageTile>
    with SingleTickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) {
    final children = widget.childrenMap[widget.page.id] ?? [];
    final hasChildren = children.isNotEmpty;
    final indentSize = widget.depth * 24.0;

    // --- LOGIC CHANGE: Read from the parameter, NOT from a BLoC ---
    final isExpanded = widget.expandedPageIds.contains(widget.page.id);

    // Trigger animation based on the state from the parameter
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
            // ... (Row and Card structure remains the same)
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
                          // ... (Chip is the same)
                          if (hasChildren)
                            IconButton(
                              icon: RotationTransition(
                                turns: Tween(begin: 0.0, end: 0.25)
                                    .animate(_controller),
                                child: const Icon(Icons.chevron_right),
                              ),
                              // --- LOGIC CHANGE: Call the function parameter ---
                              onPressed: () =>
                                  widget.onToggleExpansion(widget.page.id),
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
                  // --- UPDATE: Pass the parameters down recursively ---
                  return RecursivePageTile(
                    page: childPage,
                    childrenMap: widget.childrenMap,
                    depth: widget.depth + 1,
                    expandedPageIds: widget.expandedPageIds,
                    onToggleExpansion: widget.onToggleExpansion,
                  );
                }).toList(),
              ),
            )
        ],
      ),
    );
  }
}
