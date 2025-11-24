// --- File: features/pages/presentation/widgets/transaction_card.dart ---

import 'package:calcme/features/templates/presentation/bloc/template_bloc.dart';
import 'package:calcme/features/templates/presentation/bloc/template_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_object.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import 'expression_renderer.dart';

class TransactionCard extends StatelessWidget {
  final TransactionObject transaction;
  // RENAME pageName to pagePath for clarity
  final String? pagePath;
  final VoidCallback? onPageNameTapped;

  const TransactionCard({
    super.key,
    required this.transaction,
    // UPDATE the constructor
    this.pagePath,
    this.onPageNameTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: Padding(
        // Reduced overall vertical padding
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // UPDATE the call to this method
            _buildPagePathChip(),
            _buildHeaderAndContent(context),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  // RENAME this method for clarity
  Widget _buildPagePathChip() {
    // UPDATE the check to use pagePath
    if (pagePath == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      // Added horizontal padding here
      padding: const EdgeInsets.only(bottom: 4.0, left: 16),
      child: ActionChip(
        avatar: const Icon(Icons.description_outlined, size: 16),
        // UPDATE the label to display the full path
        label: Text(pagePath!),
        onPressed: onPageNameTapped,
        visualDensity: VisualDensity.compact,
        backgroundColor: Colors.grey.shade200,
        padding: const EdgeInsets.all(4),
      ),
    );
  }

  /// This new method combines the Header and Content into a single, tightly integrated Row.
  Widget _buildHeaderAndContent(BuildContext context) {
    return Padding(
      // Main horizontal padding for the content row
      padding: const EdgeInsets.only(left: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // The left side (Label and Expression) takes up all available space
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The label is always present in the layout tree, showing a hint if empty.
                Text(
                  transaction.label?.isNotEmpty == true
                      ? transaction.label!
                      : 'No Label',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    // Use a hint color if the label is empty
                    color: transaction.label?.isNotEmpty == true
                        ? Colors.black87
                        : Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                // Reduced spacing between label and expression
                const SizedBox(height: 2),
                ExpressionRenderer(transaction: transaction),
              ],
            ),
          ),
          // A small spacer
          const SizedBox(width: 8),
          // The right side (Result and Edit Button)
          Row(
            children: [
              Text(
                '= ${transaction.result}',
                style: const TextStyle(
                  fontSize: 20, // Slightly smaller result text
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              // The Edit button is now always visible
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit_label') {
                    _showEditLabelDialog(context, transaction);
                  } else if (value == 'save_template') {
                    _showSaveAsTemplateDialog(context, transaction);
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'edit_label',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit Label'),
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'save_template',
                    child: ListTile(
                      leading: Icon(Icons.copy_all_outlined),
                      title: Text('Save as Template'),
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'repeat',
                    enabled: false, // Will be enabled in the next step
                    child: ListTile(
                      leading: Icon(Icons.replay_outlined),
                      title: Text('Repeat Transaction'),
                    ),
                  ),
                ],
              ),
              // --- END OF UI CHANGE ---
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, right: 16.0),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          // --- THIS IS THE FIX ---
          // Changed from: DateFormat.yMd().add_jm().format(...)
          // The new format string 'MMMM d, h:mm a' produces "November 21, 3:12 PM"
          DateFormat('MMMM d, h:mm a').format(transaction.createdAt.toDate()),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}


// The dialog for editing the MAIN transaction label remains unchanged.
void _showEditLabelDialog(BuildContext context, TransactionObject transaction) {
  final controller = TextEditingController(text: transaction.label ?? '');
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Edit Main Label'),
        content: TextField(
          controller: controller,
          decoration:
              const InputDecoration(hintText: 'Add or change the main label'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final updatedTransaction =
                  transaction.copyWith(label: controller.text.trim());
              context
                  .read<LedgerPageBloc>()
                  .add(UpdateTransaction(transaction: updatedTransaction));
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}
// --- THIS IS THE NEW DIALOG HELPER FUNCTION ---
void _showSaveAsTemplateDialog(
    BuildContext context, TransactionObject transaction) {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Save as Template'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Enter template name'),
            autofocus: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Template name cannot be empty.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                // Dispatch the event to the TemplatesBloc
                context.read<TemplatesBloc>().add(CreateTemplate(
                      name: controller.text.trim(),
                      expression: transaction.expression,
                      label: transaction.label,
                    ));
                Navigator.of(dialogContext).pop();

                // Show a confirmation snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Template saved successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}
