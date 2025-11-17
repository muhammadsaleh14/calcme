// --- File: features\pages\presentation\widgets\breadcrumb_bar.dart ---

import 'package:flutter/material.dart' hide Page;
import '../../domain/entities/page.dart';

class BreadcrumbBar extends StatelessWidget {
  final List<Page> path;

  const BreadcrumbBar({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    // Return an empty container if the path is not available yet
    if (path.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Colors.grey.shade200,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(path.length * 2 - 1, (index) {
            if (index.isEven) {
              final pageIndex = index ~/ 2;
              final page = path[pageIndex];
              final isLast = pageIndex == path.length - 1;

              return _BreadcrumbItem(
                text: page.name,
                isLast: isLast,
                onTap: () {
                  // Don't do anything if it's the last item
                  if (isLast) return;

                  // Pop until we find the page we want to navigate to
                  int popCount = path.length - 1 - pageIndex;
                  for (int i = 0; i < popCount; i++) {
                    Navigator.of(context).pop();
                  }
                },
              );
            } else {
              // This is the separator
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.0),
                child: Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              );
            }
          }),
        ),
      ),
    );
  }
}

class _BreadcrumbItem extends StatelessWidget {
  final String text;
  final bool isLast;
  final VoidCallback onTap;

  const _BreadcrumbItem({
    required this.text,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLast ? null : onTap,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isLast ? FontWeight.bold : FontWeight.normal,
          color: isLast ? Colors.black : Colors.blue,
        ),
      ),
    );
  }
}
