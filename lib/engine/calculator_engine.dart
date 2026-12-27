/// Supported 4-operation arithmetic operators.
enum CalcOperator {
  add('+'),
  subtract('\u2212'),
  multiply('\u00D7'),
  divide('\u00F7');

  const CalcOperator(this.symbol);

  /// Display symbol matching the iOS Calculator keypad.
  final String symbol;
}

/// Pure-Dart state machine implementing Apple iPhone (iOS 18) basic
/// 4-operation calculator behavior with order of operations (PEMDAS),
/// backspace editing, percentage, sign toggle, AC, and repeated `=`.
class CalculatorEngine {
  static const int _maxDigits = 15;

  /// Alternating sequence of raw number strings (e.g. `'38670'`, `'-0.5'`)
  /// and [CalcOperator] tokens. Always contains at least one number token.
  List<Object> _tokens = <Object>['0'];

  String _expressionDisplay = '';
  bool _justEvaluated = false;
  bool _hasError = false;

  CalcOperator? _lastRepeatOperator;
  String? _lastRepeatOperand;

  /// Top muted gray line showing the evaluated equation (e.g. `38,670÷50,000`).
  String get expressionDisplay => _expressionDisplay;

  /// Large white primary display showing either the active expression or result.
  String get mainDisplay {
    if (_hasError) {
      return 'Error';
    }
    return _formatTokensForDisplay(_tokens);
  }

  /// Whether the engine is currently in an error state (e.g. division by zero).
  bool get hasError => _hasError;

  /// Returns the currently trailing operator if the user just tapped one.
  CalcOperator? get activeOperator {
    if (_hasError || _tokens.isEmpty) return null;
    final last = _tokens.last;
    return last is CalcOperator ? last : null;
  }

  /// Appends a single digit (`'0'`–`'9'`).
  void inputDigit(String digit) {
    assert(digit.length == 1 && digit.codeUnitAt(0) >= 48 && digit.codeUnitAt(0) <= 57);

    if (_hasError || _justEvaluated) {
      _tokens = <Object>[digit];
      _expressionDisplay = '';
      _justEvaluated = false;
      _hasError = false;
      _lastRepeatOperator = null;
      _lastRepeatOperand = null;
      return;
    }

    if (_tokens.last is CalcOperator) {
      _tokens.add(digit);
      return;
    }

    final current = _tokens.last as String;
    if (_countDigits(current) >= _maxDigits) {
      return;
    }

    if (current == '0') {
      _tokens[_tokens.length - 1] = digit;
    } else if (current == '-0') {
      _tokens[_tokens.length - 1] = '-$digit';
    } else {
      _tokens[_tokens.length - 1] = '$current$digit';
    }
  }

  /// Appends a decimal point `.` to the current operand.
  void inputDecimal() {
    if (_hasError || _justEvaluated) {
      _tokens = <Object>['0.'];
      _expressionDisplay = '';
      _justEvaluated = false;
      _hasError = false;
      _lastRepeatOperator = null;
      _lastRepeatOperand = null;
      return;
    }

    if (_tokens.last is CalcOperator) {
      _tokens.add('0.');
      return;
    }

    final current = _tokens.last as String;
    if (!current.contains('.')) {
      _tokens[_tokens.length - 1] = '$current.';
    }
  }

  /// Inserts or replaces a binary operator (`+`, `−`, `×`, `÷`).
  void inputOperator(CalcOperator op) {
    if (_hasError) return;

    if (_justEvaluated) {
      _justEvaluated = false;
      _expressionDisplay = '';
      _lastRepeatOperator = null;
      _lastRepeatOperand = null;
      _tokens.add(op);
      return;
    }

    if (_tokens.last is CalcOperator) {
      _tokens[_tokens.length - 1] = op;
      return;
    }

    final current = _tokens.last as String;
    if (current.endsWith('.')) {
      _tokens[_tokens.length - 1] = current.substring(0, current.length - 1);
    }
    _tokens.add(op);
  }

  /// Toggles the sign (`+/−`) of the current operand or result.
  void toggleSign() {
    if (_hasError) return;

    if (_justEvaluated) {
      _justEvaluated = false;
      _expressionDisplay = '';
      _lastRepeatOperator = null;
      _lastRepeatOperand = null;
    }

    if (_tokens.last is CalcOperator) {
      _tokens.add('-0');
      return;
    }

    final current = _tokens.last as String;
    if (current.startsWith('-')) {
      _tokens[_tokens.length - 1] = current.substring(1);
    } else {
      _tokens[_tokens.length - 1] = '-$current';
    }
  }

  /// Applies percentage (`%`) following iPhone Calculator conventions:
  /// - Standalone or after `×`/`÷`: divides current number by 100.
  /// - After `+`/`−`: computes `base * (current / 100)`.
  void applyPercent() {
    if (_hasError) return;

    if (_justEvaluated) {
      _justEvaluated = false;
      _expressionDisplay = '';
      _lastRepeatOperator = null;
      _lastRepeatOperand = null;
    }

    if (_tokens.last is CalcOperator) return;

    final currentStr = _tokens.last as String;
    final currentVal = double.tryParse(currentStr);
    if (currentVal == null) return;

    double result;
    if (_tokens.length >= 3) {
      final prevOp = _tokens[_tokens.length - 2] as CalcOperator;
      if (prevOp == CalcOperator.add || prevOp == CalcOperator.subtract) {
        final base = _evaluateTokens(_tokens.sublist(0, _tokens.length - 2));
        if (base == null) {
          _triggerError();
          return;
        }
        result = base * (currentVal / 100.0);
      } else {
        result = currentVal / 100.0;
      }
    } else {
      result = currentVal / 100.0;
    }

    if (result.isNaN || result.isInfinite) {
      _triggerError();
      return;
    }

    _tokens[_tokens.length - 1] = _formatRawNumber(result);
  }

  /// Deletes the last entered character or operator.
  void backspace() {
    if (_hasError) {
      clearAll();
      return;
    }

    if (_justEvaluated) {
      _justEvaluated = false;
      _expressionDisplay = '';
      _lastRepeatOperator = null;
      _lastRepeatOperand = null;
    }

    if (_tokens.last is CalcOperator) {
      _tokens.removeLast();
      return;
    }

    final current = _tokens.last as String;

    // If the result is in scientific notation, backspace resets that token.
    if (current.contains('e') || current.contains('E')) {
      if (_tokens.length == 1) {
        _tokens[0] = '0';
      } else {
        _tokens.removeLast();
      }
      return;
    }

    if (current.length <= 1 || (current.length == 2 && current.startsWith('-'))) {
      if (_tokens.length == 1) {
        _tokens[0] = '0';
      } else {
        _tokens.removeLast();
      }
    } else {
      _tokens[_tokens.length - 1] = current.substring(0, current.length - 1);
    }
  }

  /// Clears all input, history expression, and error state (`AC`).
  void clearAll() {
    _tokens = <Object>['0'];
    _expressionDisplay = '';
    _justEvaluated = false;
    _hasError = false;
    _lastRepeatOperator = null;
    _lastRepeatOperand = null;
  }

  /// Evaluates the expression (`=`), moving the formatted expression to
  /// [expressionDisplay] and placing the result in [mainDisplay].
  void evaluate() {
    if (_hasError) return;

    // Repeat last operation if user presses `=` consecutively.
    if (_justEvaluated &&
        _lastRepeatOperator != null &&
        _lastRepeatOperand != null) {
      final repeatedTokens = <Object>[
        _tokens.first,
        _lastRepeatOperator!,
        _lastRepeatOperand!,
      ];
      _expressionDisplay = _formatTokensForDisplay(repeatedTokens);
      final repeatedResult = _evaluateTokens(repeatedTokens);
      if (repeatedResult == null) {
        _triggerError();
        return;
      }
      _tokens = <Object>[_formatRawNumber(repeatedResult)];
      _justEvaluated = true;
      return;
    }

    final working = List<Object>.from(_tokens);

    // If expression ends with a trailing operator (e.g. `5 + =`),
    // mirror iOS behavior by using the evaluated prefix as the right operand.
    if (working.last is CalcOperator) {
      final prefixVal = _evaluateTokens(working.sublist(0, working.length - 1));
      if (prefixVal == null) {
        _triggerError();
        return;
      }
      working.add(_formatRawNumber(prefixVal));
    }

    // Normalize any trailing decimal dots before recording expression.
    for (var i = 0; i < working.length; i++) {
      final token = working[i];
      if (token is String && token.endsWith('.')) {
        working[i] = token.substring(0, token.length - 1);
      }
    }

    final hasOperator = working.length >= 3;
    if (hasOperator) {
      _lastRepeatOperator = working[working.length - 2] as CalcOperator;
      _lastRepeatOperand = working.last as String;
      _expressionDisplay = _formatTokensForDisplay(working);
    } else {
      _expressionDisplay = '';
    }

    final result = _evaluateTokens(working);
    if (result == null) {
      _triggerError();
      return;
    }

    _tokens = <Object>[_formatRawNumber(result)];
    _justEvaluated = true;
  }

  void _triggerError() {
    _hasError = true;
    _tokens = <Object>['0'];
    _justEvaluated = false;
    _lastRepeatOperator = null;
    _lastRepeatOperand = null;
  }

  /// Evaluates a valid alternating token list respecting PEMDAS
  /// (`×`, `÷` before `+`, `−`). Returns `null` on division by zero or overflow.
  double? _evaluateTokens(List<Object> tokens) {
    if (tokens.isEmpty) return 0;

    final values = <double>[];
    final operators = <CalcOperator>[];

    for (final token in tokens) {
      if (token is CalcOperator) {
        operators.add(token);
      } else {
        final parsed = double.tryParse(token as String);
        if (parsed == null) return null;
        values.add(parsed);
      }
    }

    if (values.isEmpty) return 0;

    // Pass 1: Multiplication and division (left-to-right).
    final reducedValues = <double>[values.first];
    final reducedOperators = <CalcOperator>[];

    for (var i = 0; i < operators.length; i++) {
      final op = operators[i];
      final nextVal = values[i + 1];

      if (op == CalcOperator.multiply) {
        final product = reducedValues.last * nextVal;
        if (product.isNaN || product.isInfinite) return null;
        reducedValues[reducedValues.length - 1] = product;
      } else if (op == CalcOperator.divide) {
        if (nextVal == 0) return null;
        final quotient = reducedValues.last / nextVal;
        if (quotient.isNaN || quotient.isInfinite) return null;
        reducedValues[reducedValues.length - 1] = quotient;
      } else {
        reducedOperators.add(op);
        reducedValues.add(nextVal);
      }
    }

    // Pass 2: Addition and subtraction (left-to-right).
    var total = reducedValues.first;
    for (var i = 0; i < reducedOperators.length; i++) {
      final op = reducedOperators[i];
      final nextVal = reducedValues[i + 1];
      if (op == CalcOperator.add) {
        total += nextVal;
      } else {
        total -= nextVal;
      }
      if (total.isNaN || total.isInfinite) return null;
    }

    return total == 0 ? 0 : total;
  }

  String _formatTokensForDisplay(List<Object> tokens) {
    final buffer = StringBuffer();
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token is CalcOperator) {
        buffer.write(token.symbol);
      } else {
        final raw = token as String;
        final formatted = _formatNumberForDisplay(raw);
        if (i > 0 && raw.startsWith('-')) {
          buffer.write('($formatted)');
        } else {
          buffer.write(formatted);
        }
      }
    }
    return buffer.toString();
  }

  /// Formats a raw numeric string with thousands commas (e.g. `38670` -> `38,670`).
  static String _formatNumberForDisplay(String raw) {
    if (raw.contains('e') || raw.contains('E')) {
      return raw.replaceFirst('-', '\u2212');
    }

    final isNegative = raw.startsWith('-');
    final unsigned = isNegative ? raw.substring(1) : raw;

    final dotIndex = unsigned.indexOf('.');
    final intPart = dotIndex == -1 ? unsigned : unsigned.substring(0, dotIndex);
    final fracPart = dotIndex == -1 ? null : unsigned.substring(dotIndex + 1);

    final formattedInt = _insertCommas(intPart);
    final signPrefix = isNegative ? '\u2212' : '';

    if (fracPart == null) {
      return '$signPrefix$formattedInt';
    }
    return '$signPrefix$formattedInt.$fracPart';
  }

  static String _insertCommas(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final remainder = digits.length % 3;
    if (remainder > 0) {
      buffer.write(digits.substring(0, remainder));
      if (digits.length > remainder) {
        buffer.write(',');
      }
    }
    for (var i = remainder; i < digits.length; i += 3) {
      buffer.write(digits.substring(i, i + 3));
      if (i + 3 < digits.length) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  static int _countDigits(String raw) {
    var count = 0;
    for (var i = 0; i < raw.length; i++) {
      final code = raw.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        count++;
      }
    }
    return count;
  }

  /// Converts a computed [double] into a clean raw numeric string free of
  /// floating-point artifacts like `0.30000000000000004`.
  static String _formatRawNumber(double value) {
    if (value == 0) return '0';

    final rounded = double.parse(value.toStringAsPrecision(12));
    if (rounded == 0) return '0';

    final absVal = rounded.abs();
    if (absVal >= 1e12 || absVal < 1e-9) {
      return _formatExponential(rounded);
    }

    final standard = rounded.toString();
    if (!standard.contains('e') && !standard.contains('E')) {
      if (standard.endsWith('.0')) {
        return standard.substring(0, standard.length - 2);
      }
      return standard;
    }

    // Values between 1e-9 and 1e-4 where Dart's default toString uses `e-`.
    var fixed = rounded.toStringAsFixed(12);
    if (fixed.contains('.')) {
      fixed = fixed.replaceFirst(RegExp(r'0+$'), '');
      fixed = fixed.replaceFirst(RegExp(r'\.$'), '');
    }
    return fixed == '-0' ? '0' : fixed;
  }

  static String _formatExponential(double value) {
    final exp = value.toStringAsExponential(6);
    final parts = exp.split('e');
    var mantissa = parts[0];
    if (mantissa.contains('.')) {
      mantissa = mantissa.replaceFirst(RegExp(r'0+$'), '');
      mantissa = mantissa.replaceFirst(RegExp(r'\.$'), '');
    }
    final exponent = parts[1].replaceFirst('+', '');
    return '${mantissa}e$exponent';
  }
}
