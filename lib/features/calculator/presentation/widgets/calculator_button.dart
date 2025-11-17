import 'package:flutter/material.dart';

// This is a reusable widget for every button on the calculator.
class CalculatorButton extends StatelessWidget {
  // The text to be displayed on the button (e.g., "7", "+", "=")
  final String text;
  // The function to be executed when the button is tapped.
  final VoidCallback onPressed;
  // Optional background color for the button.
  final Color? backgroundColor;
  // Optional text color.
  final Color? foregroundColor;
  // Optional shape for the button.
  final OutlinedBorder? shape;

  const CalculatorButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    // We use a fixed size for all buttons to ensure they are uniform.
    const buttonSize = 80.0;

    return SizedBox(
      width: buttonSize,
      height: buttonSize,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          // Use the provided background color, or the theme's default if null.
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          // Make the button circular.
          shape: shape ?? const CircleBorder(),
          // Set a larger font size for better readability.
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
          ),
        ),
        child: Text(text),
      ),
    );
  }
}
