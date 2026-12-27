import 'package:flutter/material.dart';

/// Color palette and visual tokens matching Apple's iOS 18 iPhone Calculator.
abstract final class IosCalculatorTheme {
  /// Pure OLED black canvas background.
  static const Color background = Color(0xFF000000);

  /// Secondary expression line text (e.g., `38,670÷50,000`).
  static const Color expressionText = Color(0xFF8E8E93);

  /// Primary result text (e.g., `0.7734`).
  static const Color resultText = Color(0xFFFFFFFF);

  /// Top-row utility buttons (Backspace, AC, %).
  static const Color functionButton = Color(0xFF5C5C5F);
  static const Color functionButtonPressed = Color(0xFF8E8E93);

  /// Number, decimal, and sign-toggle buttons.
  static const Color numberButton = Color(0xFF333333);
  static const Color numberButtonPressed = Color(0xFF666666);

  /// Operator and equals buttons (÷, ×, −, +, =).
  static const Color operatorButton = Color(0xFFFF9F0A);
  static const Color operatorButtonPressed = Color(0xFFFBC78D);

  /// Universal crisp white foreground used across all iOS 18 buttons.
  static const Color buttonForeground = Color(0xFFFFFFFF);
}
