// --- File: features/pages/presentation/widgets/transaction_card.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_object.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import 'expression_renderer.dart'; // <-- IMPORT FOR THE NEW WIDGET

class TransactionCard extends StatefulWidget {
  final TransactionObject transaction;
  final String? pageName;
  final VoidCallback? onPageNameTapped;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.pageName, // <-- ADD TO CONSTRUCTOR
    this.onPageNameTapped,
  });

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
               if (widget.pageName != null) ...[
                Align(
                  alignment: Alignment.topLeft,
                  child: ActionChip(
                    avatar: const Icon(Icons.description_outlined, size: 16),
                    label: Text(widget.pageName!),
                    onPressed: widget.onPageNameTapped,
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                    tooltip: 'Edit Main Label',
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

              // --- THIS SECTION IS THE PRIMARY CHANGE ---
              // It now uses the new ExpressionRenderer to build the interactive expression.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ExpressionRenderer(transaction: transaction),
                  ),
                  const SizedBox(width: 8),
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
              // --- END OF CHANGE ---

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

              if (_isExpanded && transaction.contextSnapshot.isNotEmpty)
                _buildContextSnapshot(transaction.contextSnapshot),
            ],
          ),
        ),
      ),
    );
  }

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

// Helper function to show the dialog for editing the MAIN transaction label.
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
