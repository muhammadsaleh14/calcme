// --- File: features/pages/presentation/widgets/autocomplete_suggestion_list.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../variables/domain/entities/variable.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import '../bloc/ledger_page_state.dart';

class AutocompleteSuggestionList extends StatelessWidget {
  const AutocompleteSuggestionList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LedgerPageBloc, LedgerPageState>(
      buildWhen: (previous, current) =>
          previous.autocompleteSuggestions != current.autocompleteSuggestions,
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: state.autocompleteSuggestions.isNotEmpty
              ? _buildSuggestionBox(context, state.autocompleteSuggestions)
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildSuggestionBox(BuildContext context, List<Variable> suggestions) {
    return Material(
      elevation: 8.0,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(16.0),
        topRight: Radius.circular(16.0),
      ),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 180),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          shrinkWrap: true,
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final variable = suggestions[index];
            return ListTile(
              leading: const Icon(Icons.label_outline, color: Colors.blue),
              title: Text(variable.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: Text(
                variable.currentValue.toString(),
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
              onTap: () {
                context
                    .read<LedgerPageBloc>()
                    .add(AutocompleteSuggestionSelected(variable.name));
              },
            );
          },
        ),
      ),
    );
  }
}
