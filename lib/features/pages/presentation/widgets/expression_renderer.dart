// --- File: features/pages/presentation/widgets/expression_renderer.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/transaction_object.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import '../bloc/ledger_page_state.dart';

/// Renders the transaction expression as a series of interactive chips.
class ExpressionRenderer extends StatelessWidget {
  final TransactionObject transaction;

  const ExpressionRenderer({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    // This regex finds all numbers (including decimals) AND all valid variable names.
    final RegExp operandRegex = RegExp(r'([a-zA-Z_][a-zA-Z0-9_]*|\d*\.?\d+)');
    final List<Widget> widgets = [];
    int lastMatchEnd = 0;
    int operandIndex = 0;

    for (final match in operandRegex.allMatches(transaction.expression)) {
      // Add the operator/space part that came before this operand
      if (match.start > lastMatchEnd) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              transaction.expression
                  .substring(lastMatchEnd, match.start)
                  .trim(),
              style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
            ),
          ),
        );
      }

      final operandText = match.group(0)!;
      final uniqueKey = '${operandText}_$operandIndex';
      final label = transaction.operandLabels[uniqueKey];

      // --- THIS IS THE CHANGE ---
      // We are now using our new custom _OperandChip widget.
      widgets.add(
        _OperandChip(
          value: operandText,
          label: label,
          onPressed: () {
            _showOperandLabelDialog(
                context, transaction, uniqueKey, operandText);
          },
        ),
      );
      // --- END OF CHANGE ---

      lastMatchEnd = match.end;
      operandIndex++;
    }

    // Add any trailing characters after the last operand (e.g., a closing parenthesis)
    if (lastMatchEnd < transaction.expression.length) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            transaction.expression.substring(lastMatchEnd).trim(),
            style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
          ),
        ),
      );
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 4.0, // spacing for wrapped lines
      spacing: 4.0, // horizontal spacing between elements
      children: widgets,
    );
  }
}

/// A custom chip widget that displays a label above its value.
class _OperandChip extends StatelessWidget {
  final String value;
  final String? label;
  final VoidCallback onPressed;

  const _OperandChip({
    required this.value,
    this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Using InkWell inside a Material widget to get a nice ripple effect on tap.
    return Material(
      color: label != null ? Colors.blue.shade50 : Colors.grey.shade200,
      borderRadius: BorderRadius.circular(8.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. The Label (only shown if it exists)
              if (label != null)
                Text(
                  label!,
                  style: TextStyle(
                    color: Colors.blue.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              // 2. The Original Value
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The dialog logic remains unchanged as it works correctly.
void _showOperandLabelDialog(BuildContext context,
    TransactionObject transaction, String uniqueKey, String originalValue) {
  final controller =
      TextEditingController(text: transaction.operandLabels[uniqueKey] ?? '');
  final suggestions =
      context.read<LedgerPageBloc>().state.operandLabelSuggestions;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text('Label for "$originalValue"'),
        content: Autocomplete<String>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) {
              return const Iterable<String>.empty();
            }
            return suggestions.where((String option) {
              return option
                  .toLowerCase()
                  .contains(textEditingValue.text.toLowerCase());
            });
          },
          onSelected: (String selection) {
            controller.text = selection;
            // Manually move cursor to the end after selection
            controller.selection = TextSelection.fromPosition(
                TextPosition(offset: controller.text.length));
          },
          fieldViewBuilder: (BuildContext context,
              TextEditingController fieldController,
              FocusNode fieldFocusNode,
              VoidCallback onFieldSubmitted) {
            fieldController.text = controller.text;
            fieldController.selection = TextSelection.fromPosition(
                TextPosition(offset: fieldController.text.length));
            return TextField(
              controller: fieldController,
              focusNode: fieldFocusNode,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Enter a label'),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newLabels =
                  Map<String, String>.from(transaction.operandLabels);
              final newLabelText = controller.text.trim();

              if (newLabelText.isEmpty) {
                newLabels.remove(uniqueKey);
              } else {
                newLabels[uniqueKey] = newLabelText;
              }

              final updatedTransaction =
                  transaction.copyWith(operandLabels: newLabels);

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
