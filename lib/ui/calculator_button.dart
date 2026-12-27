import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/ios_calculator_theme.dart';

/// Visual category of a calculator keypad button.
enum CalculatorButtonStyle {
  /// Top-row utility buttons: Backspace, AC, %.
  function,

  /// Digit, decimal, and sign-toggle buttons.
  number,

  /// Right-column operator and equals buttons: ÷, ×, −, +, =.
  operation,
}

/// Circular Apple iPhone-style calculator button with authentic press
/// highlighting and iOS haptic feedback.
class CalculatorButton extends StatefulWidget {
  const CalculatorButton({
    super.key,
    required this.size,
    required this.style,
    required this.onPressed,
    required this.semanticsLabel,
    this.label,
    this.icon,
    this.fontSizeFactor = 0.42,
    this.fontWeight = FontWeight.w400,
    this.isHighlighted = false,
  }) : assert(label != null || icon != null, 'Provide either label or icon.');

  final double size;
  final CalculatorButtonStyle style;
  final VoidCallback onPressed;
  final String semanticsLabel;
  final String? label;
  final Widget? icon;
  final double fontSizeFactor;
  final FontWeight fontWeight;
  final bool isHighlighted;

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
  bool _isPressed = false;

  Color get _baseColor {
    switch (widget.style) {
      case CalculatorButtonStyle.function:
        return IosCalculatorTheme.functionButton;
      case CalculatorButtonStyle.number:
        return IosCalculatorTheme.numberButton;
      case CalculatorButtonStyle.operation:
        return IosCalculatorTheme.operatorButton;
    }
  }

  Color get _pressedColor {
    switch (widget.style) {
      case CalculatorButtonStyle.function:
        return IosCalculatorTheme.functionButtonPressed;
      case CalculatorButtonStyle.number:
        return IosCalculatorTheme.numberButtonPressed;
      case CalculatorButtonStyle.operation:
        return IosCalculatorTheme.operatorButtonPressed;
    }
  }

  void _handleTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    widget.onPressed();
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
        (_isPressed || widget.isHighlighted) ? _pressedColor : _baseColor;

    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedContainer(
          duration: _isPressed
              ? const Duration(milliseconds: 25)
              : const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: widget.icon ??
              Text(
                widget.label!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: IosCalculatorTheme.buttonForeground,
                  fontSize: widget.size * widget.fontSizeFactor,
                  fontWeight: widget.fontWeight,
                  height: 1.0,
                ),
              ),
        ),
      ),
    );
  }
}

/// Custom-drawn `+/−` glyph matching Apple's iOS 18 `plus.forwardslash.minus`
/// symbol (superscript `+`, diagonal `/`, subscript `−`).
class PlusMinusIcon extends StatelessWidget {
  const PlusMinusIcon({
    super.key,
    required this.size,
    this.color = IosCalculatorTheme.buttonForeground,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PlusMinusPainter(color: color),
    );
  }
}

class _PlusMinusPainter extends CustomPainter {
  const _PlusMinusPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.085;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    // Top-left plus (+)
    final plusCenter = Offset(w * 0.27, h * 0.28);
    final plusArm = w * 0.14;
    canvas.drawLine(
      Offset(plusCenter.dx - plusArm, plusCenter.dy),
      Offset(plusCenter.dx + plusArm, plusCenter.dy),
      paint,
    );
    canvas.drawLine(
      Offset(plusCenter.dx, plusCenter.dy - plusArm),
      Offset(plusCenter.dx, plusCenter.dy + plusArm),
      paint,
    );

    // Center diagonal forward slash (/)
    canvas.drawLine(
      Offset(w * 0.68, h * 0.18),
      Offset(w * 0.30, h * 0.84),
      paint,
    );

    // Bottom-right minus (−)
    final minusCenter = Offset(w * 0.72, h * 0.73);
    final minusArm = w * 0.15;
    canvas.drawLine(
      Offset(minusCenter.dx - minusArm, minusCenter.dy),
      Offset(minusCenter.dx + minusArm, minusCenter.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PlusMinusPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
