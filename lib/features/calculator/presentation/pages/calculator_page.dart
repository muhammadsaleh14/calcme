// --- File: features\calculator\presentation\pages\calculator_page.dart ---

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/calculator_bloc.dart';
import '../bloc/calculator_event.dart';
import '../bloc/calculator_state.dart';
import '../widgets/calculator_button.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isNumericKeyboard = true;

  @override
  void initState() {
    super.initState();
    // Load all variables when the page is first created
    context.read<CalculatorBloc>().add(LoadAllVariables());

    // Listen to BLoC state changes to update the text controller
    context.read<CalculatorBloc>().stream.listen((state) {
      // Update the controller's text only if it's different from the state
      // This prevents an issue where the cursor jumps to the end on every state change
      if (_controller.text != state.expression) {
        _controller.text = state.expression;
        // Move the cursor to the end of the text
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // 1. THE DISPLAY AREA - NOW A TEXTFIELD
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                alignment: Alignment.bottomRight,
                child: BlocBuilder<CalculatorBloc, CalculatorState>(
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // We use a TextField to get a cursor and text selection
                        TextField(
                          controller: _controller,
                          onChanged: (text) {
                            // On every change from the user, fire an event
                            context
                                .read<CalculatorBloc>()
                                .add(ExpressionChanged(text));
                          },
                          autofocus: true,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 40),
                          decoration:
                              const InputDecoration(border: InputBorder.none),
                          textAlign: TextAlign.right,
                          showCursor: true,
                          // Make it read-only for our custom keyboard, but allow
                          // physical keyboard input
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
            // 2. AUTOCOMPLETE SUGGESTION BAR
            _buildAutocompleteBar(),

            // 3. THE DYNAMIC KEYBOARD
            Expanded(
              flex: 4,
              child: _isNumericKeyboard
                  ? _buildNumericKeyboard()
                  : _buildAlphabeticalKeyboard(),
            ),
          ],
        ),
      ),
    );
  }

  // AUTOCOMPLETE WIDGET
  Widget _buildAutocompleteBar() {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        if (state.autocompleteSuggestions.isEmpty) {
          return const SizedBox(height: 50); // Reserve space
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
                    // --- THIS IS THE MODIFICATION ---
                    // Dispatch an event with the selected variable name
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

  // NUMERIC KEYBOARD WIDGET
  Widget _buildNumericKeyboard() {
    final bloc = context.read<CalculatorBloc>();
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CalculatorButton(
                  text: 'AC',
                  onPressed: () => bloc.add(ClearExpression()),
                  backgroundColor: Colors.grey),
              CalculatorButton(
                  text: 'ABC',
                  onPressed: () => setState(() => _isNumericKeyboard = false),
                  backgroundColor: Colors.grey),
              CalculatorButton(
                  text: '⌫',
                  onPressed: () => bloc.add(DeleteLastCharacter()),
                  backgroundColor: Colors.grey),
              CalculatorButton(
                  text: '÷',
                  onPressed: () =>
                      bloc.add(const AppendToExpression('÷')), // Using ÷ symbol
                  backgroundColor: Colors.orange),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CalculatorButton(
                  text: '7',
                  onPressed: () => bloc.add(const AppendToExpression('7'))),
              CalculatorButton(
                  text: '8',
                  onPressed: () => bloc.add(const AppendToExpression('8'))),
              CalculatorButton(
                  text: '9',
                  onPressed: () => bloc.add(const AppendToExpression('9'))),
              CalculatorButton(
                  text: '×',
                  onPressed: () =>
                      bloc.add(const AppendToExpression('×')), // Using × symbol
                  backgroundColor: Colors.orange),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CalculatorButton(
                  text: '4',
                  onPressed: () => bloc.add(const AppendToExpression('4'))),
              CalculatorButton(
                  text: '5',
                  onPressed: () => bloc.add(const AppendToExpression('5'))),
              CalculatorButton(
                  text: '6',
                  onPressed: () => bloc.add(const AppendToExpression('6'))),
              CalculatorButton(
                  text: '-',
                  onPressed: () => bloc.add(const AppendToExpression('-')),
                  backgroundColor: Colors.orange),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CalculatorButton(
                  text: '1',
                  onPressed: () => bloc.add(const AppendToExpression('1'))),
              CalculatorButton(
                  text: '2',
                  onPressed: () => bloc.add(const AppendToExpression('2'))),
              CalculatorButton(
                  text: '3',
                  onPressed: () => bloc.add(const AppendToExpression('3'))),
              CalculatorButton(
                  text: '+',
                  onPressed: () => bloc.add(const AppendToExpression('+')),
                  backgroundColor: Colors.orange),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  flex: 2,
                  child: CalculatorButton(
                      text: '0',
                      onPressed: () => bloc.add(const AppendToExpression('0')),
                      shape: const StadiumBorder())),
              const SizedBox(width: 12),
              Expanded(
                  child: CalculatorButton(
                      text: '.',
                      onPressed: () =>
                          bloc.add(const AppendToExpression('.')))),
              const SizedBox(width: 12),
              Expanded(
                  child: CalculatorButton(
                      text: '=',
                      onPressed: () => bloc.add(CalculateExpression()),
                      backgroundColor: Colors.orange)),
            ],
          ),
        ],
      ),
    );
  }

  // ALPHABETICAL KEYBOARD WIDGET
  Widget _buildAlphabeticalKeyboard() {
    final bloc = context.read<CalculatorBloc>();
    // A simple representation of a QWERTY keyboard
    const keys = [
      ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
      ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
      ['z', 'x', 'c', 'v', 'b', 'n', 'm', '_'],
    ];

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Column(
        children: [
          // Keyboard rows
          ...keys.map((row) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: row
                    .map((key) => Expanded(
                        child: CalculatorButton(
                            text: key,
                            onPressed: () =>
                                bloc.add(AppendToExpression(key)))))
                    .toList(),
              )),
          // Bottom control row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CalculatorButton(
                  text: '123',
                  onPressed: () => setState(() => _isNumericKeyboard = true),
                  backgroundColor: Colors.grey),
              CalculatorButton(
                  text: 'space',
                  onPressed: () => bloc.add(const AppendToExpression(' ')),
                  backgroundColor: Colors.grey),
              CalculatorButton(
                  text: '⌫',
                  onPressed: () => bloc.add(DeleteLastCharacter()),
                  backgroundColor: Colors.grey),
              CalculatorButton(
                  text: '=',
                  onPressed: () => bloc.add(CalculateExpression()),
                  backgroundColor: Colors.orange),
            ],
          ),
        ],
      ),
    );
  }
}
