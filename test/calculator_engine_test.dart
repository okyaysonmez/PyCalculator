import 'package:flutter_test/flutter_test.dart';
import 'package:py_calculator/engine/calculator_engine.dart';

void main() {
  group('CalculatorEngine', () {
    late CalculatorEngine engine;

    setUp(() {
      engine = CalculatorEngine();
    });

    test('initial state displays 0 and empty expression', () {
      expect(engine.mainDisplay, '0');
      expect(engine.expressionDisplay, '');
      expect(engine.hasError, isFalse);
    });

    test('matches screenshot example: 38,670 ÷ 50,000 = 0.7734', () {
      for (final d in ['3', '8', '6', '7', '0']) {
        engine.inputDigit(d);
      }
      expect(engine.mainDisplay, '38,670');

      engine.inputOperator(CalcOperator.divide);
      expect(engine.mainDisplay, '38,670\u00F7');

      for (final d in ['5', '0', '0', '0', '0']) {
        engine.inputDigit(d);
      }
      expect(engine.mainDisplay, '38,670\u00F750,000');

      engine.evaluate();
      expect(engine.expressionDisplay, '38,670\u00F750,000');
      expect(engine.mainDisplay, '0.7734');
    });

    test('basic 4 operations work accurately', () {
      // Addition: 125 + 375 = 500
      for (final d in ['1', '2', '5']) {
        engine.inputDigit(d);
      }
      engine.inputOperator(CalcOperator.add);
      for (final d in ['3', '7', '5']) {
        engine.inputDigit(d);
      }
      engine.evaluate();
      expect(engine.mainDisplay, '500');

      // Subtraction: 500 − 120 = 380 (continuing from previous result)
      engine.inputOperator(CalcOperator.subtract);
      for (final d in ['1', '2', '0']) {
        engine.inputDigit(d);
      }
      engine.evaluate();
      expect(engine.mainDisplay, '380');

      // Multiplication: 380 × 2 = 760
      engine.inputOperator(CalcOperator.multiply);
      engine.inputDigit('2');
      engine.evaluate();
      expect(engine.mainDisplay, '760');

      // Division: 760 ÷ 4 = 190
      engine.inputOperator(CalcOperator.divide);
      engine.inputDigit('4');
      engine.evaluate();
      expect(engine.mainDisplay, '190');
    });

    test('respects order of operations (PEMDAS)', () {
      // 2 + 3 × 4 = 14
      engine.inputDigit('2');
      engine.inputOperator(CalcOperator.add);
      engine.inputDigit('3');
      engine.inputOperator(CalcOperator.multiply);
      engine.inputDigit('4');
      engine.evaluate();
      expect(engine.expressionDisplay, '2+3\u00D74');
      expect(engine.mainDisplay, '14');
    });

    test('eliminates floating-point display artifacts (0.1 + 0.2 = 0.3)', () {
      engine.inputDigit('0');
      engine.inputDecimal();
      engine.inputDigit('1');
      engine.inputOperator(CalcOperator.add);
      engine.inputDigit('0');
      engine.inputDecimal();
      engine.inputDigit('2');
      engine.evaluate();
      expect(engine.mainDisplay, '0.3');
    });

    test('handles division by zero cleanly and recovers on next digit', () {
      engine.inputDigit('9');
      engine.inputOperator(CalcOperator.divide);
      engine.inputDigit('0');
      engine.evaluate();
      expect(engine.hasError, isTrue);
      expect(engine.mainDisplay, 'Error');

      engine.inputDigit('7');
      expect(engine.hasError, isFalse);
      expect(engine.mainDisplay, '7');
    });

    test('replaces operator when pressed consecutively', () {
      engine.inputDigit('8');
      engine.inputOperator(CalcOperator.add);
      engine.inputOperator(CalcOperator.multiply);
      engine.inputDigit('5');
      engine.evaluate();
      expect(engine.mainDisplay, '40');
    });

    test('backspace deletes digits and operators cleanly', () {
      engine.inputDigit('1');
      engine.inputDigit('2');
      engine.inputOperator(CalcOperator.add);
      engine.inputDigit('3');
      expect(engine.mainDisplay, '12+3');

      engine.backspace();
      expect(engine.mainDisplay, '12+');

      engine.backspace();
      expect(engine.mainDisplay, '12');

      engine.backspace();
      expect(engine.mainDisplay, '1');

      engine.backspace();
      expect(engine.mainDisplay, '0');
    });

    test('AC clears everything', () {
      engine.inputDigit('9');
      engine.inputOperator(CalcOperator.add);
      engine.inputDigit('1');
      engine.evaluate();
      expect(engine.mainDisplay, '10');
      expect(engine.expressionDisplay, '9+1');

      engine.clearAll();
      expect(engine.mainDisplay, '0');
      expect(engine.expressionDisplay, '');
    });

    test('percent follows iPhone rules for standalone, additive, and multiplicative', () {
      // Standalone: 50 % -> 0.5
      engine.inputDigit('5');
      engine.inputDigit('0');
      engine.applyPercent();
      expect(engine.mainDisplay, '0.5');

      // Additive: 200 + 10 % = 220
      engine.clearAll();
      engine.inputDigit('2');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.inputOperator(CalcOperator.add);
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.applyPercent();
      engine.evaluate();
      expect(engine.mainDisplay, '220');

      // Multiplicative: 200 × 10 % = 20
      engine.clearAll();
      engine.inputDigit('2');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.inputOperator(CalcOperator.multiply);
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.applyPercent();
      engine.evaluate();
      expect(engine.mainDisplay, '20');
    });

    test('toggleSign switches positive and negative numbers', () {
      engine.inputDigit('4');
      engine.inputDigit('2');
      engine.toggleSign();
      expect(engine.mainDisplay, '\u221242');

      engine.toggleSign();
      expect(engine.mainDisplay, '42');
    });

    test('repeated equals repeats the last operation', () {
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.inputOperator(CalcOperator.add);
      engine.inputDigit('5');
      engine.evaluate();
      expect(engine.mainDisplay, '15');

      engine.evaluate();
      expect(engine.mainDisplay, '20');

      engine.evaluate();
      expect(engine.mainDisplay, '25');
    });
  });
}
