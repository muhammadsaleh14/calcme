// --- File: features\calculator\presentation\pages\calculator_page.dart ---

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
      body: SafeArea(
        child: Column(
          children: [
            // --- 1. THE DISPLAY AREA ---
            // This is now the ONLY Expanded widget. It will greedily take up
            // all available space that the other fixed-height widgets don't use.
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                alignment: Alignment.bottomRight,
                child: BlocBuilder<CalculatorBloc, CalculatorState>(
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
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
            // This has a fixed height of 50.
            _buildAutocompleteBar(),

            // --- 3. THE KEYBOARD WITH A FIXED HEIGHT ---
            // We replace the Expanded widget with a SizedBox.
            // This guarantees the keyboard has a consistent height and sits
            // snugly at the bottom of the column.
            SizedBox(
              height: 267, // Same fixed height as the Ledger keyboard
              child: CustomKeyboard(
                mode: KeyboardMode.calculator,
                onCharacterAppend: (char) => bloc.add(AppendToExpression(char)),
                onDelete: () => bloc.add(DeleteLastCharacter()),
                onCalculate: () => bloc.add(CalculateExpression()),
              ),
            ),
          ],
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
