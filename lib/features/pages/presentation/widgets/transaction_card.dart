// --- File: features/pages/presentation/widgets/transaction_card.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_object.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';

class TransactionCard extends StatefulWidget {
  final TransactionObject transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  State<TransactionCard> createState() => _TransactionCardState();
}

class _TransactionCardState extends State<TransactionCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat.yMd().add_jm();
    final transaction = widget.transaction;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      elevation: 2,
      child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // This Expanded widget ensures the label and date take up
                  // available space, pushing the button to the right.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (transaction.label != null &&
                            transaction.label!.isNotEmpty)
                          Text(
                            transaction.label!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        // Add some spacing only if there is a label
                        if (transaction.label != null &&
                            transaction.label!.isNotEmpty)
                          const SizedBox(height: 4),
                        Text(
                          formatter.format(transaction.createdAt.toDate()),
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  // The new Edit Button
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                    tooltip: 'Edit Label',
                    // Use a small constraint to make the tap target reasonable
                    // without adding too much visual padding.
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    splashRadius: 20,
                    onPressed: () {
                      _showEditLabelDialog(context, transaction);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // The expression and result row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      transaction.expression,
                      style: const TextStyle(
                        fontSize: 20,
                        fontFamily: 'monospace',
                        color: Colors.black54,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    ' = ${transaction.result}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),

              // The "Saved as" chip for variables
              if (transaction.assignedVariable != null &&
                  transaction.assignedVariable!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text('Saved as: ',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                      Chip(
                        label: Text(transaction.assignedVariable!),
                        backgroundColor: Colors.blue.shade100,
                      ),
                    ],
                  ),
                ),

              // The expandable context snapshot section
              if (_isExpanded && transaction.contextSnapshot.isNotEmpty)
                _buildContextSnapshot(transaction.contextSnapshot),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget to build the context snapshot view when expanded
  Widget _buildContextSnapshot(Map<String, double> snapshot) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Context at time of calculation:',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 8),
          ...snapshot.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('  • ${entry.key}',
                      style: const TextStyle(fontFamily: 'monospace')),
                  Text(entry.value.toString(),
                      style: const TextStyle(fontFamily: 'monospace')),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

// Helper function to show the dialog for editing a transaction's label.
// This is placed outside the State class.
void _showEditLabelDialog(BuildContext context, TransactionObject transaction) {
  final controller = TextEditingController(text: transaction.label ?? '');

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Edit Label'),
        content: TextField(
          controller: controller,
          decoration:
              const InputDecoration(hintText: 'Add or change the label'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Create an updated transaction object using the copyWith method
              final updatedTransaction =
                  transaction.copyWith(label: controller.text.trim());

              // Dispatch the event to the BLoC to handle the update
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
