/// Math Expression Evaluator
/// Supports: +, -, *, /, parentheses ()
/// Example: "20+3*(9+8)" → 71.0

class MathExpression {
  /// Evaluates a math expression string and returns the result
  /// Returns null if the expression is invalid
  static double? evaluate(String expression) {
    try {
      // Remove all whitespace
      final cleaned = expression.replaceAll(RegExp(r'\s+'), '');
      
      // If it's just a number, return it
      final simpleNumber = double.tryParse(cleaned);
      if (simpleNumber != null) return simpleNumber;
      
      // Check if it contains math operators
      if (!RegExp(r'[+\-*/()]').hasMatch(cleaned)) {
        return double.tryParse(cleaned);
      }
      
      // Validate characters (only digits, operators, parentheses, decimal point)
      if (!RegExp(r'^[\d+\-*/().]+$').hasMatch(cleaned)) {
        return null;
      }
      
      // Parse and evaluate
      final parser = _ExpressionParser(cleaned);
      return parser.parse();
    } catch (e) {
      return null;
    }
  }
  
  /// Check if a string looks like a math expression
  static bool isExpression(String input) {
    final cleaned = input.replaceAll(RegExp(r'\s+'), '');
    // Contains operators and valid characters
    return RegExp(r'[+\-*/()]').hasMatch(cleaned) &&
           RegExp(r'^[\d+\-*/().]+$').hasMatch(cleaned);
  }
}

/// Simple recursive descent parser for math expressions
class _ExpressionParser {
  final String _input;
  int _pos = 0;
  
  _ExpressionParser(this._input);
  
  double parse() {
    final result = _parseExpression();
    if (_pos < _input.length) {
      throw FormatException('Unexpected character at position $_pos');
    }
    return result;
  }
  
  // Expression: Term (('+' | '-') Term)*
  double _parseExpression() {
    var result = _parseTerm();
    
    while (_pos < _input.length) {
      final op = _current;
      if (op == '+') {
        _advance();
        result += _parseTerm();
      } else if (op == '-') {
        _advance();
        result -= _parseTerm();
      } else {
        break;
      }
    }
    
    return result;
  }
  
  // Term: Factor (('*' | '/') Factor)*
  double _parseTerm() {
    var result = _parseFactor();
    
    while (_pos < _input.length) {
      final op = _current;
      if (op == '*') {
        _advance();
        result *= _parseFactor();
      } else if (op == '/') {
        _advance();
        final divisor = _parseFactor();
        if (divisor == 0) throw FormatException('Division by zero');
        result /= divisor;
      } else {
        break;
      }
    }
    
    return result;
  }
  
  // Factor: Number | '(' Expression ')' | '-' Factor
  double _parseFactor() {
    // Handle negative numbers
    if (_current == '-') {
      _advance();
      return -_parseFactor();
    }
    
    // Handle parentheses
    if (_current == '(') {
      _advance();
      final result = _parseExpression();
      if (_current != ')') {
        throw FormatException('Missing closing parenthesis');
      }
      _advance();
      return result;
    }
    
    // Parse number
    return _parseNumber();
  }
  
  double _parseNumber() {
    final start = _pos;
    
    // Consume digits and decimal point
    while (_pos < _input.length && 
           (RegExp(r'[\d.]').hasMatch(_input[_pos]))) {
      _advance();
    }
    
    if (start == _pos) {
      throw FormatException('Expected number at position $_pos');
    }
    
    final numStr = _input.substring(start, _pos);
    final result = double.tryParse(numStr);
    if (result == null) {
      throw FormatException('Invalid number: $numStr');
    }
    
    return result;
  }
  
  String get _current => _pos < _input.length ? _input[_pos] : '';
  
  void _advance() => _pos++;
}
