// --- File: features\notebook\presentation\widgets\recursive_page_tile.dart ---

import 'package:flutter/material.dart' hide Page;
import '../../../pages/domain/entities/page.dart';
import '../../../pages/presentation/pages/ledger_page.dart';
// Import the helper function we created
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

class _RecursivePageTileState extends State<RecursivePageTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // Check if the current page has any children
    final children = widget.childrenMap[widget.page.id] ?? [];
    final hasChildren = children.isNotEmpty;

    return Column(
      children: [
        // Wrap the ListTile to detect the long press for the context menu
        GestureDetector(
          onLongPress: () {
            // Call the helper to show the bottom sheet menu with actions
            showPageActionsMenu(context, widget.page);
          },
          child: ListTile(
            contentPadding: EdgeInsets.only(left: 16.0 + (widget.depth * 20.0)),
            leading: hasChildren
                ? IconButton(
                    icon: Icon(
                      _isExpanded ? Icons.expand_more : Icons.chevron_right,
                    ),
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                  )
                : const SizedBox(
                    width: 48), // Maintain alignment for items without children
            title: Text(widget.page.name),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LedgerPage(pageId: widget.page.id),
                ),
              );
            },
          ),
        ),
        // The recursive part of the widget, shown when expanded
        if (_isExpanded && hasChildren)
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Column(
              children: children.map((childPage) {
                // The recursive call to build the next level of the tree
                return RecursivePageTile(
                  page: childPage,
                  childrenMap: widget.childrenMap,
                  depth: widget.depth + 1,
                );
              }).toList(),
            ),
          )
      ],
    );
  }
}
