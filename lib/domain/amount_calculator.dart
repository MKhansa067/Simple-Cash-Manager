class AmountCalculator {
  static int? eval(String expression) {
    try {
      final sanitized = expression.replaceAll('×', '*').replaceAll('÷', '/').replaceAll(' ', '');
      if (sanitized.isEmpty) return null;
      
      final tokens = _tokenize(sanitized);
      if (tokens.isEmpty) return null;
      
      return _parseExpression(tokens);
    } catch (e) {
      return null;
    }
  }

  static List<String> _tokenize(String s) {
    final res = <String>[];
    String currentNum = '';
    for (int i = 0; i < s.length; i++) {
      final char = s[i];
      if ('0123456789'.contains(char)) {
        currentNum += char;
      } else if ('+-*/'.contains(char)) {
        if (currentNum.isNotEmpty) {
          res.add(currentNum);
          currentNum = '';
        }
        res.add(char);
      }
    }
    if (currentNum.isNotEmpty) res.add(currentNum);
    return res;
  }

  static int _parseExpression(List<String> tokens) {
    // Basic Shunting-yard or simple precedence parser
    // For +, -, *, / only
    
    // Process * and / first
    final mid = <dynamic>[];
    for (int i = 0; i < tokens.length; i++) {
      if (tokens[i] == '*' || tokens[i] == '/') {
        final op = tokens[i];
        final left = mid.removeLast() as int;
        final right = int.parse(tokens[++i]);
        if (op == '*') {
          mid.add(left * right);
        } else {
          if (right == 0) throw Exception('DivByZero');
          mid.add(left ~/ right);
        }
      } else if ('+-'.contains(tokens[i])) {
        mid.add(tokens[i]);
      } else {
        mid.add(int.parse(tokens[i]));
      }
    }

    // Process + and -
    int res = mid[0] as int;
    for (int i = 1; i < mid.length; i += 2) {
      final op = mid[i] as String;
      final right = mid[i + 1] as int;
      if (op == '+') {
        res += right;
      } else {
        res -= right;
      }
    }
    return res;
  }
}
