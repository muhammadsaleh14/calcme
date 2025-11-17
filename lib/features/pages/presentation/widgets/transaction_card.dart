// --- File: features\pages\presentation\widgets\transaction_card.dart ---

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import the new package for date formatting
import '../../domain/entities/transaction_object.dart';

class TransactionCard extends StatelessWidget {
  final TransactionObject transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    // A formatter for a clean date and time display (e.g., "Nov 16, 3:45 PM")
    final DateFormat formatter = DateFormat.yMd().add_jm();

    return Card(
      // Use a shape for a slightly more modern look
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Row 1: Label and Timestamp ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display the label only if it exists
                if (transaction.label != null && transaction.label!.isNotEmpty)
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
                // Display the formatted timestamp
                Text(
                  formatter.format(transaction.createdAt.toDate()),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),

            // Add spacing only if there was a label
            if (transaction.label != null && transaction.label!.isNotEmpty)
              const SizedBox(height: 12),

            // --- Row 2: Expression and Result ---
            // A simple way to represent the expression and result
            // A RichText widget could be used for more complex styling
            Row(
              children: [
                Expanded(
                  child: Text(
                    transaction.expression,
                    style: const TextStyle(
                      fontSize: 20,
                      fontFamily: 'monospace', // Gives a calculator-like feel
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
                    color: Colors.blue, // Make the result stand out
                  ),
                ),
              ],
            ),

            // --- Row 3: Assigned Variable ---
            // Display this section only if a variable was assigned
            if (transaction.assignedVariable != null &&
                transaction.assignedVariable!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'Saved as: ',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    Chip(
                      label: Text(
                        transaction.assignedVariable!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      backgroundColor: Colors.blue.shade100,
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
