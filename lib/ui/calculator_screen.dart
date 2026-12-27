import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/calculator_engine.dart';
import '../theme/ios_calculator_theme.dart';
import 'calculator_button.dart';

/// Main Apple iPhone-style basic calculator screen.
///
/// Matches the clean iOS 18 OLED black layout with the 5x4 circular keypad
/// and two-line right-aligned display, intentionally omitting both top
/// toolbar buttons (history and scientific mode).
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorEngine _engine = CalculatorEngine();

  void _update(VoidCallback action) {
    setState(action);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: IosCalculatorTheme.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: IosCalculatorTheme.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              const horizontalPadding = 16.0;
              const spacing = 12.0;
              const columns = 4;
              const rows = 5;

              final availableWidth =
                  math.max(0.0, constraints.maxWidth - (horizontalPadding * 2));
              final widthBasedSize =
                  (availableWidth - (spacing * (columns - 1))) / columns;

              // Ensure the keypad leaves comfortable display room even on
              // compact iPhone screens (e.g. iPhone SE).
              final maxKeypadHeight = constraints.maxHeight * 0.64;
              final heightBasedSize =
                  (maxKeypadHeight - (spacing * (rows - 1))) / rows;

              final buttonSize = math.max(
                44.0,
                math.min(widthBasedSize, heightBasedSize),
              );

              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  horizontalPadding,
                  12.0,
                  horizontalPadding,
                  14.0,
                ),
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: _buildDisplayArea(),
                    ),
                    const SizedBox(height: 16.0),
                    _buildKeypad(buttonSize: buttonSize, spacing: spacing),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDisplayArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 40.0,
            child: Align(
              alignment: Alignment.bottomRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  _engine.expressionDisplay,
                  key: const Key('expression_display'),
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: IosCalculatorTheme.expressionText,
                    fontSize: 30.0,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4.0),
          SizedBox(
            height: 88.0,
            child: Align(
              alignment: Alignment.bottomRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  _engine.mainDisplay,
                  key: const Key('main_display'),
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: IosCalculatorTheme.resultText,
                    fontSize: 76.0,
                    fontWeight: FontWeight.w300,
                    height: 1.05,
                    letterSpacing: -1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad({
    required double buttonSize,
    required double spacing,
  }) {
    final activeOp = _engine.activeOperator;

    Widget buildRow(List<Widget> children) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) SizedBox(width: spacing),
            children[i],
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Row 1: Backspace, AC, %, ÷
        buildRow(<Widget>[
          CalculatorButton(
            key: const Key('btn_backspace'),
            size: buttonSize,
            style: CalculatorButtonStyle.function,
            semanticsLabel: 'Backspace',
            icon: Icon(
              CupertinoIcons.delete_left,
              color: IosCalculatorTheme.buttonForeground,
              size: buttonSize * 0.36,
            ),
            onPressed: () => _update(_engine.backspace),
          ),
          CalculatorButton(
            key: const Key('btn_ac'),
            size: buttonSize,
            style: CalculatorButtonStyle.function,
            semanticsLabel: 'All Clear',
            label: 'AC',
            fontSizeFactor: 0.34,
            onPressed: () => _update(_engine.clearAll),
          ),
          CalculatorButton(
            key: const Key('btn_percent'),
            size: buttonSize,
            style: CalculatorButtonStyle.function,
            semanticsLabel: 'Percent',
            label: '%',
            fontSizeFactor: 0.40,
            onPressed: () => _update(_engine.applyPercent),
          ),
          CalculatorButton(
            key: const Key('btn_divide'),
            size: buttonSize,
            style: CalculatorButtonStyle.operation,
            semanticsLabel: 'Divide',
            label: CalcOperator.divide.symbol,
            fontSizeFactor: 0.50,
            isHighlighted: activeOp == CalcOperator.divide,
            onPressed: () =>
                _update(() => _engine.inputOperator(CalcOperator.divide)),
          ),
        ]),
        SizedBox(height: spacing),

        // Row 2: 7, 8, 9, ×
        buildRow(<Widget>[
          _digitButton('7', buttonSize),
          _digitButton('8', buttonSize),
          _digitButton('9', buttonSize),
          CalculatorButton(
            key: const Key('btn_multiply'),
            size: buttonSize,
            style: CalculatorButtonStyle.operation,
            semanticsLabel: 'Multiply',
            label: CalcOperator.multiply.symbol,
            fontSizeFactor: 0.48,
            isHighlighted: activeOp == CalcOperator.multiply,
            onPressed: () =>
                _update(() => _engine.inputOperator(CalcOperator.multiply)),
          ),
        ]),
        SizedBox(height: spacing),

        // Row 3: 4, 5, 6, −
        buildRow(<Widget>[
          _digitButton('4', buttonSize),
          _digitButton('5', buttonSize),
          _digitButton('6', buttonSize),
          CalculatorButton(
            key: const Key('btn_subtract'),
            size: buttonSize,
            style: CalculatorButtonStyle.operation,
            semanticsLabel: 'Subtract',
            label: CalcOperator.subtract.symbol,
            fontSizeFactor: 0.50,
            isHighlighted: activeOp == CalcOperator.subtract,
            onPressed: () =>
                _update(() => _engine.inputOperator(CalcOperator.subtract)),
          ),
        ]),
        SizedBox(height: spacing),

        // Row 4: 1, 2, 3, +
        buildRow(<Widget>[
          _digitButton('1', buttonSize),
          _digitButton('2', buttonSize),
          _digitButton('3', buttonSize),
          CalculatorButton(
            key: const Key('btn_add'),
            size: buttonSize,
            style: CalculatorButtonStyle.operation,
            semanticsLabel: 'Add',
            label: CalcOperator.add.symbol,
            fontSizeFactor: 0.50,
            isHighlighted: activeOp == CalcOperator.add,
            onPressed: () =>
                _update(() => _engine.inputOperator(CalcOperator.add)),
          ),
        ]),
        SizedBox(height: spacing),

        // Row 5: +/−, 0, ., =
        buildRow(<Widget>[
          CalculatorButton(
            key: const Key('btn_sign'),
            size: buttonSize,
            style: CalculatorButtonStyle.number,
            semanticsLabel: 'Toggle Sign',
            icon: PlusMinusIcon(size: buttonSize * 0.40),
            onPressed: () => _update(_engine.toggleSign),
          ),
          _digitButton('0', buttonSize),
          CalculatorButton(
            key: const Key('btn_decimal'),
            size: buttonSize,
            style: CalculatorButtonStyle.number,
            semanticsLabel: 'Decimal Point',
            label: '.',
            fontSizeFactor: 0.46,
            onPressed: () => _update(_engine.inputDecimal),
          ),
          CalculatorButton(
            key: const Key('btn_equals'),
            size: buttonSize,
            style: CalculatorButtonStyle.operation,
            semanticsLabel: 'Equals',
            label: '=',
            fontSizeFactor: 0.50,
            onPressed: () => _update(_engine.evaluate),
          ),
        ]),
      ],
    );
  }

  Widget _digitButton(String digit, double buttonSize) {
    return CalculatorButton(
      key: Key('btn_$digit'),
      size: buttonSize,
      style: CalculatorButtonStyle.number,
      semanticsLabel: digit,
      label: digit,
      fontSizeFactor: 0.42,
      onPressed: () => _update(() => _engine.inputDigit(digit)),
    );
  }
}
