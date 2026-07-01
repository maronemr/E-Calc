import 'package:math_expressions/math_expressions.dart';

class ResistanceParser {
  static double? parse(String value) {
    if (value.isEmpty) return null;
    try {
      String expr = value
          .replaceAll('M', '*1000000')
          .replaceAll('k', '*1000')
          .replaceAll('u', '*0.000001')
          .replaceAll('n', '*0.000000001')
          .replaceAll('p', '*0.000000000001')
          .replaceAll('m', '*0.001');

      int iterations = 0;
      while (expr.contains('//') && iterations < 10) {
        iterations++;
        final match = RegExp(r'([^+()]+)\s*\/\/\s*([^+()]+)').firstMatch(expr);
        if (match != null) {
          final a = match.group(1)!.trim();
          final b = match.group(2)!.trim();
          final replacement = '1/(1/($a) + 1/($b))';
          expr = expr.replaceFirst(match.group(0)!, replacement);
        } else {
          break;
        }
      }

      final parser = Parser();
      final expressionObj = parser.parse(expr);
      final contextModel = ContextModel();
      final result = expressionObj.evaluate(EvaluationType.REAL, contextModel);

      if (result.isInfinite || result.isNaN) return null;
      return result;
    } catch (e) {
      return null;
    }
  }

  static String formatResult(double value) {
    if (value.isNaN || value.isInfinite) return 'غير محدد';
    if (value >= 1e6) return '${(value / 1e6).toStringAsPrecision(6)}MΩ';
    if (value >= 1e3) return '${(value / 1e3).toStringAsPrecision(6)}kΩ';
    if (value >= 1) return '${value.toStringAsPrecision(6)}Ω';
    if (value >= 1e-3) return '${(value * 1e3).toStringAsPrecision(6)}mΩ';
    if (value >= 1e-6) return '${(value * 1e6).toStringAsPrecision(6)}μΩ';
    return value.toStringAsPrecision(6) + 'Ω';
  }

  static String formatResultNoUnit(double value) {
    if (value.isNaN || value.isInfinite) return 'غير محدد';
    if (value == value.toInt()) return value.toInt().toString();
    return value.toStringAsPrecision(6);
  }
}