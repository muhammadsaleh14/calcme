// --- File: features\variables\presentation\pages\variables_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/pages/presentation/pages/filtered_transactions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/variables_bloc.dart';
import '../bloc/variables_event.dart';
import '../bloc/variables_state.dart';

class VariablesPage extends StatelessWidget {
  const VariablesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<VariablesBloc>()..add(LoadVariables()),
      child: Scaffold(
        appBar: AppBar(title: const Text('My Variables')),
        body: const VariablesView(),
        floatingActionButton: Builder(builder: (context) {
          return FloatingActionButton(
            onPressed: () => _showAddVariableDialog(context),
            child: const Icon(Icons.add),
          );
        }),
      ),
    );
  }
}

class VariablesView extends StatelessWidget {
  const VariablesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VariablesBloc, VariablesState>(
      builder: (context, state) {
        if (state.status == VariablesStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.variables.isEmpty) {
          return const Center(child: Text('No variables yet. Create one!'));
        }

        return ListView.builder(
          itemCount: state.variables.length,
          itemBuilder: (context, index) {
            final variable = state.variables[index];
            return Dismissible(
              key: Key(variable.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                context
                    .read<VariablesBloc>()
                    .add(DeleteVariable(variableId: variable.id));
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: InkWell(
                   borderRadius:
                      BorderRadius.circular(10.0), // Match Card's shape
                  onTap: () {
                    // Navigate to the new page, passing the variable name.
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => FilteredTransactionsPage(
                            variableName: variable.name),
                      ),
                    );
                  },
                  child: ListTile(
                    title: Text(variable.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Text(
                      variable.currentValue.toString(),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// Helper function to show a dialog for creating a new variable
void _showAddVariableDialog(BuildContext context) {
  final nameController = TextEditingController();
  final valueController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Create New Variable'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                    hintText: 'Variable Name (e.g., tax_rate)'),
                // --- THIS IS THE IMPLEMENTED VALIDATION LOGIC ---
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name cannot be empty';
                  }
                  // Regex: Must start with a letter or underscore,
                  // and can only contain letters, numbers, or underscores.
                  final validNameRegex = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');
                  if (!validNameRegex.hasMatch(value)) {
                    return 'Invalid format. Use letters, numbers, or _.';
                  }
                  return null; // Return null if the input is valid
                },
              ),
              TextFormField(
                controller: valueController,
                decoration: const InputDecoration(
                    hintText: 'Initial Value (e.g., 15.5)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Value cannot be empty';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // The validate() method now triggers our new regex check.
              // If it fails, the code inside the 'if' block won't run.
              if (formKey.currentState!.validate()) {
                context.read<VariablesBloc>().add(AddVariable(
                      name: nameController.text.trim(),
                      value: double.parse(valueController.text),
                    ));
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Create'),
          ),
        ],
      );
    },
  );
}
