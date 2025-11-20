// --- File: features\common\widgets\keyboard_button.dart ---

import 'dart:async'; // Import the async library for Timer
import 'package:flutter/material.dart';

const kKeyboardBackgroundColor = Color(0xFF212121);
const kNumberButtonColor = Color(0xFF424242);
const kOperatorButtonColor = Colors.orange;
const kUtilityButtonColor = Color(0xFF424242);

class KeyboardButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final int flex;
  final bool isBackspace;

  const KeyboardButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = kNumberButtonColor,
    this.flex = 1,
    this.isBackspace = false,
  });

  @override
  State<KeyboardButton> createState() => _KeyboardButtonState();
}

class _KeyboardButtonState extends State<KeyboardButton> {
  Timer? _timer;

  void _onTapUp(TapUpDetails details) {
    _timer?.cancel();
    _timer = null;
  }

  void _onTapDown(TapDownDetails details) {
    widget.onPressed();
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      widget.onPressed();
    });
  }

  void _onTapCancel() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttonContent = ElevatedButton(
      // For the backspace button, the GestureDetector handles all press actions.
      // So, we disable the button's own onPressed to prevent double triggers.
      onPressed: widget.isBackspace ? null : widget.onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: widget.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(
        widget.text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          // --- THIS IS THE FIX ---
          // Explicitly set the text color to white.
          // This overrides the default disabled color, making the text visible.
          color: Colors.white,
        ),
      ),
    );

    return Expanded(
      flex: widget.flex,
      child: Padding(
        padding: const EdgeInsets.all(1.0),
        child: widget.isBackspace
            ? GestureDetector(
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                // We use a Behavior to make sure the gesture is captured
                // even on the disabled button content.
                behavior: HitTestBehavior.opaque,
                child: buttonContent,
              )
            : buttonContent,
      ),
    );
  }
}
