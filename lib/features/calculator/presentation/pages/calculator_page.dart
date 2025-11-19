// --- File: features\calculator\presentation\pages\calculator_page.dart ---

import 'package:calcme/features/notebook/presentation/pages/topic_selector_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../common/widgets/custom_keyboard.dart';
import '../bloc/calculator_bloc.dart';
import '../bloc/calculator_event.dart';
import '../bloc/calculator_state.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<CalculatorBloc>();
    bloc.add(LoadAllVariables());

    bloc.stream.listen((state) {
      if (_controller.text != state.expression) {
        _controller.text = state.expression;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CalculatorBloc>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocListener<CalculatorBloc, CalculatorState>(
        listenWhen: (prev, curr) =>
            prev.successMessage != curr.successMessage ||
            prev.error != curr.error,
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: Colors.green,
              ),
            );
          }
          // Also show an error snackbar if the save fails
          if (state.error != null && state.result == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              // --- 1. THE DISPLAY AREA ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: BlocBuilder<CalculatorBloc, CalculatorState>(
                    builder: (context, state) {
                      // Determine if the save button should be enabled.
                      final bool canSave =
                          state.result != null && state.error == null;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // --- THIS IS THE NEW SAVE BUTTON ---
                          // It's wrapped in a Row to align it to the left.
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.save_alt_outlined),
                                color:
                                    canSave ? Colors.orange : Colors.grey[800],
                                iconSize: 28,
                                tooltip: 'Save to Notebook',
                                onPressed: canSave
                                    ? () async {
                                        final selectedPageId =
                                            await Navigator.push<String>(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const TopicSelectorPage(),
                                          ),
                                        );

                                        if (selectedPageId != null) {
                                          // --- DISPATCH THE EVENT ---
                                          bloc.add(SaveCalculationToLedger(
                                            expression: state.expression,
                                            result: state.result!,
                                            pageId: selectedPageId,
                                          ));
                                        }
                                      }
                                    : null, // `null` onPressed automatically disables the button.
                              ),
                            ],
                          ),
                          // A little spacing
                          const SizedBox(height: 10),

                          // The TextField for the expression
                          TextField(
                            controller: _controller,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 40),
                            decoration:
                                const InputDecoration(border: InputBorder.none),
                            textAlign: TextAlign.right,
                            showCursor: true,
                            readOnly: true,
                          ),
                          // The result/error display
                          if (state.result != null || state.error != null)
                            Text(
                              state.error ?? state.result ?? '',
                              style: TextStyle(
                                color: state.error != null
                                    ? Colors.redAccent
                                    : Colors.white,
                                fontSize: 80,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // --- 2. AUTOCOMPLETE SUGGESTION BAR ---
              _buildAutocompleteBar(),

              // --- 3. THE KEYBOARD WITH A FIXED HEIGHT ---
              SizedBox(
                height: 267,
                child: CustomKeyboard(
                  mode: KeyboardMode.calculator,
                  onCharacterAppend: (char) =>
                      bloc.add(AppendToExpression(char)),
                  onDelete: () => bloc.add(DeleteLastCharacter()),
                  onCalculate: () => bloc.add(CalculateExpression()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAutocompleteBar() {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        if (state.autocompleteSuggestions.isEmpty) {
          return const SizedBox(height: 50);
        }
        return SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: state.autocompleteSuggestions.map((variable) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ActionChip(
                  label: Text(variable.name),
                  onPressed: () {
                    context
                        .read<CalculatorBloc>()
                        .add(AutocompleteSuggestionSelected(variable.name));
                  },
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
