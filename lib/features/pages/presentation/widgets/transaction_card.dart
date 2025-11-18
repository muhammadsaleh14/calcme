// --- File: features\pages\presentation\widgets\transaction_card.dart ---

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_object.dart';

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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (transaction.label != null &&
                      transaction.label!.isNotEmpty)
                    Expanded(
                      child: Text(
                        transaction.label!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  Text(
                    formatter.format(transaction.createdAt.toDate()),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              if (transaction.label != null && transaction.label!.isNotEmpty)
                const SizedBox(height: 12),

              // REVERTED to a simple Row with a Text widget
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
