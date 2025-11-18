// --- File: features\common\widgets\keyboard_button.dart ---

import 'package:flutter/material.dart';

// Color constants remain the same
const kKeyboardBackgroundColor = Color(0xFF212121);
const kNumberButtonColor = Color(0xFF424242);
const kOperatorButtonColor = Colors.orange;
const kUtilityButtonColor = Color(0xFF424242);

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
        padding: const EdgeInsets.all(1.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            // Make padding slightly more compact
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(
            text,
            // Adjust font size for a more compact look
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
