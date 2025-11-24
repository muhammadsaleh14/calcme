// --- File: features\pages\presentation\widgets\new_transaction_input_card.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import '../bloc/ledger_page_state.dart';

class NewTransactionInputCard extends StatelessWidget {
  final TextEditingController labelController;
  final FocusNode labelFocusNode;
  final TextEditingController expressionController;
  final FocusNode expressionFocusNode;
  final VoidCallback onTemplateButtonPressed;

  const NewTransactionInputCard({
    super.key,
    required this.labelController,
    required this.labelFocusNode,
    required this.expressionController,
    required this.expressionFocusNode,
    required this.onTemplateButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Standard TextField for the main transaction label
            TextField(
              controller: labelController,
              focusNode: labelFocusNode,
              // --- CHANGE 1: Set readOnly to true to hide the system keyboard ---
              readOnly: true,
              // --- ADD 1: But explicitly show the cursor for a good UX ---
              showCursor: true,
              onChanged: (value) {
                context.read<LedgerPageBloc>().add(LabelChanged(value));
              },
              decoration: InputDecoration(
                hintText: 'Add a label (optional)',
                border: InputBorder.none,
                prefixIcon: const Icon(Icons.label_outline),
                // --- ADD THE NEW BUTTON HERE ---
                suffixIcon: IconButton(
                  icon: const Icon(Icons.copy_all_outlined),
                  tooltip: 'New from Template',
                  onPressed: onTemplateButtonPressed, // <-- USE THE CALLBACK
                ),
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(),

            // Standard TextField for the expression
            TextField(
              controller: expressionController,
              focusNode: expressionFocusNode,
              // --- CHANGE 2: Set readOnly to true to hide the system keyboard ---
              readOnly: true,
              // --- ADD 2: But explicitly show the cursor for a good UX ---
              showCursor: true,
              onChanged: (value) {
                context.read<LedgerPageBloc>().add(ExpressionChanged(value));
              },
              decoration: InputDecoration(
                hintText: 'e.g., rent or income - 50',
                border: InputBorder.none,
                prefixIcon: const Icon(Icons.calculate_outlined),
                suffixText: context.select(
                  (LedgerPageBloc bloc) => bloc.state.faintSuggestionResult,
                ),
                suffixStyle: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                onPressed: () {
                  // Unfocus to hide the custom keyboard after saving
                  FocusScope.of(context).unfocus();
                  context.read<LedgerPageBloc>().add(CommitTransaction());
                },
                label: const Text('Save Transaction'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
