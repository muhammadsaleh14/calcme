// --- File: features\pages\presentation\widgets\new_transaction_input_card.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import '../bloc/ledger_page_state.dart';

class NewTransactionInputCard extends StatefulWidget {
  const NewTransactionInputCard({super.key});

  @override
  State<NewTransactionInputCard> createState() =>
      _NewTransactionInputCardState();
}

class _NewTransactionInputCardState extends State<NewTransactionInputCard> {
  // ADD A CONTROLLER FOR THE LABEL
  final _labelController = TextEditingController();
  final _expressionController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // ADD A LISTENER FOR THE LABEL CONTROLLER
    _labelController.addListener(() {
      context.read<LedgerPageBloc>().add(
            LabelChanged(_labelController.text),
          );
    });

    _expressionController.addListener(() {
      context.read<LedgerPageBloc>().add(
            ExpressionChanged(_expressionController.text),
          );
    });
  }

  @override
  void dispose() {
    // DISPOSE THE NEW CONTROLLER
    _labelController.dispose();
    _expressionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LedgerPageBloc, LedgerPageState>(
      // This listener now clears both text fields after a successful commit
      listener: (context, state) {
        // UPDATE THE LISTENER TO MANAGE BOTH CONTROLLERS
        if (_expressionController.text != state.currentExpression) {
          _expressionController.text = state.currentExpression;
        }
        if (_labelController.text != state.currentLabel) {
          _labelController.text = state.currentLabel;
        }
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // --- ADD THE NEW TEXTFIELD FOR THE LABEL ---
              TextField(
                controller: _labelController,
                decoration: const InputDecoration(
                  hintText: 'Add a label (optional)',
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.label_outline),
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Divider(),

              // This is the primary input field for the calculation
              TextField(
                controller: _expressionController,
                decoration: InputDecoration(
                  hintText: 'e.g., rent or income - 50',
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.calculate_outlined),
                  // The faint suggestion appears as you type
                  suffixText: context.select(
                    (LedgerPageBloc bloc) => bloc.state.faintSuggestionResult,
                  ),
                  suffixStyle:
                      const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  onPressed: () {
                    // Dispatch the commit event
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
      ),
    );
  }
}
