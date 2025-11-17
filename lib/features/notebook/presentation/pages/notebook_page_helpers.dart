// --- File: features\notebook\presentation\pages\notebook_page_helpers.dart ---

import 'package:flutter/material.dart' hide Page;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../pages/domain/entities/page.dart';
import '../bloc/notebook_bloc.dart';
import '../bloc/notebook_event.dart';

// 1. The Main Context Menu (Bottom Sheet)
void showPageActionsMenu(BuildContext context, Page page) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) {
      return Wrap(
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Sub-Topic'),
            onTap: () {
              Navigator.of(ctx).pop(); // Close the bottom sheet
              showCreateOrRenameDialog(context, parentPageId: page.id);
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Rename'),
            onTap: () {
              Navigator.of(ctx).pop();
              showCreateOrRenameDialog(context, pageToRename: page);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.of(ctx).pop();
              _showDeleteConfirmationDialog(context, page);
            },
          ),
        ],
      );
    },
  );
}

// 2. The Create/Rename Dialog (Combined for code reuse)
void showCreateOrRenameDialog(
  BuildContext context, {
  String? parentPageId,
  Page? pageToRename,
}) {
  final isRenaming = pageToRename != null;
  final controller =
      TextEditingController(text: isRenaming ? pageToRename.name : '');

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(isRenaming ? 'Rename Topic' : 'Create Sub-Topic'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Topic Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                if (isRenaming) {
                  context.read<NotebookBloc>().add(UpdatePageName(
                        pageId: pageToRename.id,
                        newName: controller.text,
                      ));
                } else {
                  context.read<NotebookBloc>().add(CreatePage(
                        name: controller.text,
                        parentPageId: parentPageId,
                      ));
                }
                Navigator.of(dialogContext).pop();
              }
            },
            child: Text(isRenaming ? 'Rename' : 'Create'),
          ),
        ],
      );
    },
  );
}

// 3. The Delete Confirmation Dialog
void _showDeleteConfirmationDialog(BuildContext context, Page page) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text('Delete "${page.name}"?'),
        content: const Text(
            'Are you sure? This action will also delete all sub-topics within this topic and cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotebookBloc>().add(DeletePage(pageId: page.id));
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
}
