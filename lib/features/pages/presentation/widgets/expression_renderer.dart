// --- File: features/pages/presentation/widgets/expression_renderer.dart ---

import 'package:calcme/features/pages/presentation/bloc/ledger_page_bloc.dart';
import 'package:calcme/features/pages/presentation/bloc/ledger_page_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/transaction_object.dart';

/// Renders the transaction expression as a series of interactive chips.
class ExpressionRenderer extends StatelessWidget {
  final TransactionObject transaction;

  const ExpressionRenderer({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final RegExp operandRegex = RegExp(r'([a-zA-Z_][a-zA-Z0-9_]*|\d*\.?\d+)');
    final List<Widget> widgets = [];
    int lastMatchEnd = 0;
    int operandIndex = 0;

    for (final match in operandRegex.allMatches(transaction.expression)) {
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

      // --- NEW LOGIC: DETECT IF OPERAND IS A VARIABLE OR A NUMBER ---
      final bool isVariable = double.tryParse(operandText) == null;

      if (isVariable) {
        // --- THIS IS A VARIABLE ---
        final snapshotValue = transaction.contextSnapshot[operandText];
        widgets.add(
          _OperandChip(
            displayText: operandText, // e.g., "tax_rate"
            subText: snapshotValue?.toString(), // e.g., "0.07"
            isVariable: true, // This flag will change the styling
            onPressed: null, // Variables are not tappable for labeling
          ),
        );
      } else {
        // --- THIS IS A NUMBER ---
        final uniqueKey = '${operandText}_$operandIndex';
        final label = transaction.operandLabels[uniqueKey];
        widgets.add(
          _OperandChip(
            displayText: operandText, // e.g., "150"
            subText: label, // e.g., "Groceries"
            isVariable: false,
            onPressed: () {
              // Numbers are tappable
              _showOperandLabelDialog(
                  context, transaction, uniqueKey, operandText);
            },
          ),
        );
      }
      // --- END OF NEW LOGIC ---

      lastMatchEnd = match.end;
      operandIndex++;
    }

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
      runSpacing: 4.0,
      spacing: 4.0,
      children: widgets,
    );
  }
}

/// A custom chip widget that displays a sub-text (label or value) above its main text.
/// It changes its style based on whether it represents a variable or a labeled number.
class _OperandChip extends StatelessWidget {
  final String displayText;
  final String? subText;
  final bool isVariable;
  final VoidCallback? onPressed;

  const _OperandChip({
    required this.displayText,
    this.subText,
    required this.isVariable,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Determine colors based on the type of operand
    final Color backgroundColor = isVariable
        ? Colors.green.shade50 // Distinct color for variables
        : subText != null
            ? Colors.blue.shade50 // Color for user-labeled numbers
            : Colors.grey.shade200; // Color for plain numbers

    final Color subTextColor = isVariable
        ? Colors.green.shade900 // Darker green for variable value
        : Colors.blue.shade800; // Blue for user label

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(8.0),
      child: InkWell(
        onTap:
            onPressed, // Will be null for variables, disabling the tap effect
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. The Sub-Text (Label or Snapshot Value)
              if (subText != null)
                Text(
                  subText!,
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              // 2. The Original Value (Number or Variable Name)
              Text(
                displayText,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isVariable ? FontWeight.w600 : FontWeight.w500,
                  color: Colors.black87,
                  fontFamily: isVariable ? 'monospace' : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- From file: features/pages/presentation/widgets/expression_renderer.dart ---

// --- From file: features/pages/presentation/widgets/expression_renderer.dart ---

// --- From file: features/pages/presentation/widgets/expression_renderer.dart ---

void _showOperandLabelDialog(BuildContext context,
    TransactionObject transaction, String uniqueKey, String originalValue) {
  // This is the "outer" controller. The "Save" button will read its final value.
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
          // The options builder now correctly triggers on every keystroke.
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

          // When a suggestion is selected, we update the controller that
          // the text field is ACTUALLY using.
          onSelected: (String selection) {
            // Note: onSelected automatically updates the fieldController's text.
            // We just need to sync it back to our main controller.
            controller.text = selection;
          },

          fieldViewBuilder: (BuildContext context,
              // This is the internal controller that Autocomplete listens to.
              TextEditingController fieldController,
              FocusNode fieldFocusNode,
              VoidCallback onFieldSubmitted) {
            // --- THIS IS THE FIX ---

            // 1. Sync initial value: Give the internal controller the starting text.
            fieldController.text = controller.text;

            // 2. Create the listener: On EVERY keystroke the user makes in the
            //    TextField, this listener will fire.
            void listener() {
              // 3. Sync back: We update our "outer" controller with the text
              //    from the internal one.
              controller.text = fieldController.text;
            }

            fieldController.addListener(listener);

            // We must also remove the listener when the dialog is disposed
            // to prevent memory leaks.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!fieldFocusNode.hasPrimaryFocus &&
                  fieldFocusNode.context != null &&
                  !dialogContext.mounted) {
                fieldController.removeListener(listener);
              }
            });

            // 4. The TextField MUST use the internal `fieldController` for
            //    the Autocomplete to receive updates.
            return TextField(
              controller:
                  fieldController, // <-- Use the INTERNAL controller here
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

              // Thanks to our listener, this "outer" controller now has the correct, final text.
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
