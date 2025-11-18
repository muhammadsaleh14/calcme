// --- File: features/notebook/presentation/widgets/recursive_page_tile.dart ---

import 'package:flutter/material.dart' hide Page;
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

// Add 'SingleTickerProviderStateMixin' for animations
class _RecursivePageTileState extends State<RecursivePageTile>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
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

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.childrenMap[widget.page.id] ?? [];
    final hasChildren = children.isNotEmpty;
    final indentSize = widget.depth * 24.0;

    return Padding(
      // Add horizontal padding for the entire widget group
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // This Row creates the visual indentation line effect
          Row(
            children: [
              // The indentation space
              SizedBox(width: indentSize),
              // The vertical line for nested items
              if (widget.depth > 0)
                Container(
                  height: 56, // Standard list tile height
                  width: 24,
                  alignment: Alignment.center,
                  child: const VerticalDivider(
                    thickness: 1.5,
                  ),
                ),
              // The main content card, expanded to fill remaining space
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
                        _isExpanded
                            ? Icons.folder_open_outlined
                            : Icons.folder_outlined,
                        color: Colors.blue,
                      ),
                      title: Text(widget.page.name,
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      // The trailing section now holds our action buttons
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Show a badge with the sub-topic count
                          if (hasChildren)
                            Chip(
                              label: Text(children.length.toString()),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              backgroundColor: Colors.blue.shade50,
                            ),
                          // The expand/collapse button
                          if (hasChildren)
                            IconButton(
                              icon: RotationTransition(
                                turns: Tween(begin: 0.0, end: 0.25)
                                    .animate(_controller),
                                child: const Icon(Icons.chevron_right),
                              ),
                              onPressed: _toggleExpanded,
                            ),
                          // The "more actions" button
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

          // The animated, recursive part of the widget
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
