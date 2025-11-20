// --- File: features\common\widgets\custom_keyboard.dart ---

import 'package:calcme/features/common/widgets/custom_keyboard_controller.dart';
import 'package:flutter/material.dart';
import 'keyboard_button.dart';

enum KeyboardMode {
  /// Standard calculator behavior where '=' triggers a calculation.
  calculator,

  /// Ledger behavior where '=' is a character for assignments.
  ledger,
}

class CustomKeyboard extends StatefulWidget {
  final ValueSetter<String> onCharacterAppend;
  final VoidCallback onDelete;
  final VoidCallback onCalculate;
  final KeyboardMode mode;
  final CustomKeyboardController? controller;

  const CustomKeyboard({
    super.key,
    required this.onCharacterAppend,
    required this.onDelete,
    required this.onCalculate,
    this.controller,
    this.mode = KeyboardMode.calculator,
  });

  @override
  State<CustomKeyboard> createState() => _CustomKeyboardState();
}

class _CustomKeyboardState extends State<CustomKeyboard>
    implements CustomKeyboardStateDelegate {
  bool _isNumericView = true;

  @override
  void initState() {
    super.initState();
    // This is the crucial link. When the keyboard state is created,
    // it tells the controller, "Hey, I'm the delegate you should talk to."
    widget.controller?.attach(this);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: kKeyboardBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _isNumericView ? _buildNumericPad() : _buildAlphabeticalPad(),
        ],
      ),
    );
  }

  @override
  void showAlphabeticalView() {
    if (mounted && _isNumericView) {
      setState(() => _isNumericView = false);
    }
  }

  @override
  void showNumericView() {
    if (mounted && !_isNumericView) {
      setState(() => _isNumericView = true);
    }
  }

  Widget _buildNumericPad() {
    return Column(
      children: [
        Row(
          children: [
            KeyboardButton(
                text: '(',
                onPressed: () => widget.onCharacterAppend('('),
                backgroundColor: kUtilityButtonColor),
            KeyboardButton(
                text: ')',
                onPressed: () => widget.onCharacterAppend(')'),
                backgroundColor: kUtilityButtonColor),
            KeyboardButton(
                text: 'ABC',
                onPressed: () => setState(() => _isNumericView = false),
                backgroundColor: kUtilityButtonColor),
            KeyboardButton(
              text: '⌫',
              onPressed: widget.onDelete,
              backgroundColor: kUtilityButtonColor,
              isBackspace: true,
            ),
          ],
        ),
        Row(
          children: [
            KeyboardButton(
                text: '7', onPressed: () => widget.onCharacterAppend('7')),
            KeyboardButton(
                text: '8', onPressed: () => widget.onCharacterAppend('8')),
            KeyboardButton(
                text: '9', onPressed: () => widget.onCharacterAppend('9')),
            KeyboardButton(
                text: '÷',
                onPressed: () => widget.onCharacterAppend('÷'),
                backgroundColor: kOperatorButtonColor),
          ],
        ),
        Row(
          children: [
            KeyboardButton(
                text: '4', onPressed: () => widget.onCharacterAppend('4')),
            KeyboardButton(
                text: '5', onPressed: () => widget.onCharacterAppend('5')),
            KeyboardButton(
                text: '6', onPressed: () => widget.onCharacterAppend('6')),
            KeyboardButton(
                text: '×',
                onPressed: () => widget.onCharacterAppend('×'),
                backgroundColor: kOperatorButtonColor),
          ],
        ),
        Row(
          children: [
            KeyboardButton(
                text: '1', onPressed: () => widget.onCharacterAppend('1')),
            KeyboardButton(
                text: '2', onPressed: () => widget.onCharacterAppend('2')),
            KeyboardButton(
                text: '3', onPressed: () => widget.onCharacterAppend('3')),
            KeyboardButton(
                text: '-',
                onPressed: () => widget.onCharacterAppend('-'),
                backgroundColor: kOperatorButtonColor),
          ],
        ),
        Row(
          children: [
            KeyboardButton(
                text: '.', onPressed: () => widget.onCharacterAppend('.')),
            KeyboardButton(
                text: '0', onPressed: () => widget.onCharacterAppend('0')),
            KeyboardButton(
                text: '=',
                onPressed: widget.mode == KeyboardMode.calculator
                    ? widget.onCalculate
                    : () => widget.onCharacterAppend('='),
                backgroundColor: kOperatorButtonColor),
            KeyboardButton(
                text: '+',
                onPressed: () => widget.onCharacterAppend('+'),
                backgroundColor: kOperatorButtonColor),
          ],
        ),
      ],
    );
  }

  /// Builds the alphabetical (QWERTY) keypad with a functional bottom row.
  Widget _buildAlphabeticalPad() {
    const topKeys = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
    const midKeys = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
    const botKeys = ['z', 'x', 'c', 'v', 'b', 'n', 'm', '_'];

    return Column(
      children: [
        Row(
          children: [
            KeyboardButton(
                text: '(',
                onPressed: () => widget.onCharacterAppend('('),
                backgroundColor: kUtilityButtonColor),
            KeyboardButton(
                text: ')',
                onPressed: () => widget.onCharacterAppend(')'),
                backgroundColor: kUtilityButtonColor),
            KeyboardButton(
                text: '123',
                onPressed: () => setState(() => _isNumericView = true),
                backgroundColor: kUtilityButtonColor),
            KeyboardButton(
              text: '⌫',
              onPressed: widget.onDelete,
              backgroundColor: kUtilityButtonColor,
              isBackspace: true,
            ),
          ],
        ),
        Row(
          children: topKeys
              .map((k) => KeyboardButton(
                  text: k, onPressed: () => widget.onCharacterAppend(k)))
              .toList(),
        ),
        Row(
          children: midKeys
              .map((k) => KeyboardButton(
                  text: k, onPressed: () => widget.onCharacterAppend(k)))
              .toList(),
        ),
        Row(
          children: botKeys
              .map((k) => KeyboardButton(
                  text: k, onPressed: () => widget.onCharacterAppend(k)))
              .toList(),
        ),
        // --- THIS IS THE NEW, FUNCTIONAL BOTTOM ROW ---
        // It replaces the empty SizedBox.
        Row(
          children: [
            // A wider space bar using the 'flex' property.
            KeyboardButton(
              text: 'space',
              onPressed: () => widget.onCharacterAppend(' '),
              flex: 4, // Make it take up more space
              backgroundColor: kUtilityButtonColor,
            ),
            KeyboardButton(
                text: '+',
                onPressed: () => widget.onCharacterAppend('+'),
                backgroundColor: kOperatorButtonColor),
            KeyboardButton(
                text: '-',
                onPressed: () => widget.onCharacterAppend('-'),
                backgroundColor: kOperatorButtonColor),
            KeyboardButton(
                text: '*',
                onPressed: () => widget.onCharacterAppend('*'),
                backgroundColor: kOperatorButtonColor),
            KeyboardButton(
                text: '÷',
                onPressed: () => widget.onCharacterAppend('÷'),
                backgroundColor: kOperatorButtonColor),
            // A button to switch back to the numeric view.
            // KeyboardButton(
            //   // Change text based on mode. A checkmark could also be an Icon.
            //   text: widget.mode == KeyboardMode.ledger ? 'Save' : 'Done',
            //   onPressed: () {
            //     if (widget.mode == KeyboardMode.ledger) {
            //       // In ledger mode, this button saves the transaction.
            //       widget.onCalculate();
            //     } else {
            //       // In other modes, it just hides the alpha keyboard.
            //       setState(() => _isNumericView = true);
            //     }
            //   },
            //   flex: 2,
            //   backgroundColor: widget.mode == KeyboardMode.ledger
            //       ? kOperatorButtonColor // Make it stand out like an action button
            //       : kUtilityButtonColor,
            // ),
            // The equals/calculate button is still available.
            KeyboardButton(
              text: '=',
              onPressed: widget.mode == KeyboardMode.calculator
                  ? widget.onCalculate
                  : () => widget.onCharacterAppend('='),
              flex: 1,
              backgroundColor: kOperatorButtonColor,
            ),
          ],
        )
      ],
    );
  }
}
