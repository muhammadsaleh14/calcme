// --- File: features\common\widgets\custom_keyboard.dart ---

import 'package:flutter/material.dart';
import 'keyboard_button.dart';

/// A reusable custom keyboard widget for calculations.
///
/// This keyboard provides a consistent input experience for both the
/// stand-alone calculator and the ledger.
class CustomKeyboard extends StatefulWidget {
  /// Callback for when a character (number, letter, operator) is pressed.
  final ValueSetter<String> onCharacterAppend;

  /// Callback for when the delete/backspace button is pressed.
  final VoidCallback onDelete;

  /// Callback for when the equals/calculate button is pressed.
  final VoidCallback onCalculate;

  const CustomKeyboard({
    super.key,
    required this.onCharacterAppend,
    required this.onDelete,
    required this.onCalculate,
  });

  @override
  State<CustomKeyboard> createState() => _CustomKeyboardState();
}

class _CustomKeyboardState extends State<CustomKeyboard> {
  bool _isNumericView = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kKeyboardBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTopRow(),
          Expanded(
            child: Row(
              children: [
                // The main keypad area that switches between numbers and letters
                Expanded(
                  flex: 3,
                  child: _isNumericView
                      ? _buildNumericPad()
                      : _buildAlphabeticalPad(),
                ),
                // The persistent operator column
                Expanded(
                  flex: 1,
                  child: _buildOperatorColumn(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the top utility row (ABC, parentheses, delete).
  Widget _buildTopRow() {
    return Row(
      children: [
        KeyboardButton(
          text: _isNumericView ? 'ABC' : '123',
          onPressed: () => setState(() => _isNumericView = !_isNumericView),
          backgroundColor: kUtilityButtonColor,
        ),
        KeyboardButton(
          text: '(',
          onPressed: () => widget.onCharacterAppend('('),
          backgroundColor: kUtilityButtonColor,
        ),
        KeyboardButton(
          text: ')',
          onPressed: () => widget.onCharacterAppend(')'),
          backgroundColor: kUtilityButtonColor,
        ),
        KeyboardButton(
          text: '⌫',
          onPressed: widget.onDelete,
          backgroundColor: kUtilityButtonColor,
        ),
      ],
    );
  }

  /// Builds the 4x3 numeric keypad including the decimal point.
  Widget _buildNumericPad() {
    return Column(
      children: [
        Row(
          children: [
            KeyboardButton(
                text: '7', onPressed: () => widget.onCharacterAppend('7')),
            KeyboardButton(
                text: '8', onPressed: () => widget.onCharacterAppend('8')),
            KeyboardButton(
                text: '9', onPressed: () => widget.onCharacterAppend('9')),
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
          ],
        ),
        Row(
          children: [
            KeyboardButton(
                text: '0',
                onPressed: () => widget.onCharacterAppend('0'),
                flex: 2),
            KeyboardButton(
                text: '.', onPressed: () => widget.onCharacterAppend('.')),
          ],
        ),
      ],
    );
  }

  /// Builds the persistent vertical operator column.
  Widget _buildOperatorColumn() {
    return Column(
      children: [
        KeyboardButton(
            text: '÷',
            onPressed: () => widget.onCharacterAppend('÷'),
            backgroundColor: kOperatorButtonColor),
        KeyboardButton(
            text: '×',
            onPressed: () => widget.onCharacterAppend('×'),
            backgroundColor: kOperatorButtonColor),
        KeyboardButton(
            text: '-',
            onPressed: () => widget.onCharacterAppend('-'),
            backgroundColor: kOperatorButtonColor),
        KeyboardButton(
            text: '+',
            onPressed: () => widget.onCharacterAppend('+'),
            backgroundColor: kOperatorButtonColor),
        KeyboardButton(
            text: '=',
            onPressed: widget.onCalculate,
            backgroundColor: kOperatorButtonColor),
      ],
    );
  }

  /// Builds the alphabetical (QWERTY) keypad.
  Widget _buildAlphabeticalPad() {
    const keys = [
      ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
      ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
      ['z', 'x', 'c', 'v', 'b', 'n', 'm', '_'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          children: row.map((key) {
            return KeyboardButton(
              text: key,
              onPressed: () => widget.onCharacterAppend(key),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
