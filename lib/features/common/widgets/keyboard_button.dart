// --- File: features\common\widgets\keyboard_button.dart ---

import 'package:flutter/material.dart';

// Define some consistent colors for the keyboard
const kKeyboardBackgroundColor = Color(0xFF212121);
const kNumberButtonColor = Color(0xFF424242);
const kOperatorButtonColor = Colors.orange;
const kUtilityButtonColor = Color(0xFF616161);

class KeyboardButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final int flex;

  const KeyboardButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = kNumberButtonColor,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
