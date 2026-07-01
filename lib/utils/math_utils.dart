import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;

class ComplexNumber {
  final double real;
  final double imaginary;
  ComplexNumber(this.real, this.imaginary);

  ComplexNumber operator +(ComplexNumber other) =>
      ComplexNumber(real + other.real, imaginary + other.imaginary);

  ComplexNumber operator -(ComplexNumber other) =>
      ComplexNumber(real - other.real, imaginary - other.imaginary);

  ComplexNumber operator *(ComplexNumber other) =>
      ComplexNumber(
        real * other.real - imaginary * other.imaginary,
        real * other.imaginary + imaginary * other.real,
      );

  ComplexNumber operator /(ComplexNumber other) {
    final den = other.real * other.real + other.imaginary * other.imaginary;
    return ComplexNumber(
      (real * other.real + imaginary * other.imaginary) / den,
      (imaginary * other.real - real * other.imaginary) / den,
    );
  }

  ComplexNumber conjugate() => ComplexNumber(real, -imaginary);
  double abs() => math.sqrt(real * real + imaginary * imaginary);
  double arg() => math.atan2(imaginary, real);
}

class MathUtils {
  static double? evaluate(String expression) {
    try {
      String expr = expression
          .replaceAll('÷', '/')
          .replaceAll('×', '*')
          .replaceAll('−', '-')
          .replaceAll('π', 'pi')
          .replaceAll('e', 'e')
          .replaceAll('^', '**');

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
    if (value == value.toInt()) return value.toInt().toString();
    return value.toStringAsPrecision(12);
  }

  static ComplexNumber? parseComplex(String str) {
    str = str.trim().replaceAll(' ', '');
    final regex = RegExp(r'^([\d.]+)([+-])([\d.]+)i$');
    final match = regex.firstMatch(str);
    if (match != null) {
      final re = double.tryParse(match.group(1)!) ?? 0;
      final im = (match.group(2) == '+' ? 1 : -1) * (double.tryParse(match.group(3)!) ?? 0);
      return ComplexNumber(re.toDouble(), im.toDouble());
    }
    final num = double.tryParse(str);
    if (num != null) return ComplexNumber(num, 0);
    return null;
  }

  static String formatComplex(ComplexNumber c) {
    if (c.imaginary.abs() < 1e-12) return c.real.toStringAsPrecision(10);
    if (c.real.abs() < 1e-12) return '${c.imaginary.toStringAsPrecision(10)}i';
    return '${c.real.toStringAsPrecision(10)}${c.imaginary >= 0 ? '+' : ''}${c.imaginary.toStringAsPrecision(10)}i';
  }

  static List<double> parseData(String data) {
    return data.split(',').map((s) => double.tryParse(s.trim()) ?? 0).toList();
  }

  static double mean(List<double> data) {
    if (data.isEmpty) return 0;
    return data.reduce((a, b) => a + b) / data.length;
  }

  static double stdDev(List<double> data) {
    if (data.length < 2) return 0;
    final m = mean(data);
    final variance = data.map((x) => (x - m) * (x - m)).reduce((a, b) => a + b) / data.length;
    return math.sqrt(variance);
  }

  static double sum(List<double> data) => data.reduce((a, b) => a + b);
  static int count(List<double> data) => data.length;

  static String linearRegression(List<double> data) {
    if (data.length < 2) return 'يحتاج نقطتين على الأقل';
    final xs = List.generate(data.length, (i) => (i + 1).toDouble());
    final n = data.length;
    final sx = xs.reduce((a, b) => a + b);
    final sy = data.reduce((a, b) => a + b);
    final sxx = xs.map((x) => x * x).reduce((a, b) => a + b);
    final sxy = xs.asMap().map((i, x) => MapEntry(i, x * data[i])).values.reduce((a, b) => a + b);
    final a = (n * sxy - sx * sy) / (n * sxx - sx * sx);
    final b = (sy - a * sx) / n;
    return 'y = ${a.toStringAsPrecision(6)} x + ${b.toStringAsPrecision(6)}';
  }

  static String toBase(int number, int base) {
    if (number == 0) return '0';
    const digits = '0123456789ABCDEF';
    String result = '';
    int n = number;
    while (n > 0) {
      result = digits[n % base] + result;
      n ~/= base;
    }
    return result;
  }

  static int fromBase(String number, int base) {
    return int.parse(number, radix: base);
  }

  static String solveQuadratic(double a, double b, double c) {
    if (a == 0) return 'a لا يمكن أن تكون صفراً';
    final delta = b * b - 4 * a * c;
    if (delta >= 0) {
      final x1 = (-b + math.sqrt(delta)) / (2 * a);
      final x2 = (-b - math.sqrt(delta)) / (2 * a);
      return 'x₁ = ${x1.toStringAsPrecision(10)}, x₂ = ${x2.toStringAsPrecision(10)}';
    } else {
      final real = -b / (2 * a);
      final imag = math.sqrt(-delta) / (2 * a);
      return 'x₁ = ${real.toStringAsPrecision(6)} + ${imag.toStringAsPrecision(6)}i, x₂ = ${real.toStringAsPrecision(6)} - ${imag.toStringAsPrecision(6)}i';
    }
  }

  static String solveCubic(double a, double b, double c, double d) {
    if (a == 0) return 'a لا يمكن أن تكون صفراً';
    double fn(double x) => a * x * x * x + b * x * x + c * x + d;
    double df(double x) => 3 * a * x * x + 2 * b * x + c;
    final roots = <double>[];
    final guesses = [-10.0, -5, 0, 5, 10];
    for (var guess in guesses) {
      var x = guess;
      for (var i = 0; i < 100; i++) {
        final fx = fn(x.toDouble());
        if (fx.abs() < 1e-10) break;
        final dfx = df(x.toDouble());
        if (dfx.abs() < 1e-12) break;
        x = x - fx / dfx;
      }
      if (x.isFinite && !roots.any((r) => (r - x).abs() < 1e-6)) {
        roots.add(x.toDouble());
      }
      if (roots.length >= 3) break;
    }
    if (roots.length < 3 && roots.isNotEmpty) {
      final r1 = roots[0];
      final p = b / a + r1;
      final q = c / a + r1 * p;
      final disc = p * p - 4 * q;
      if (disc >= 0) {
        roots.add((-p + math.sqrt(disc)) / 2);
        roots.add((-p - math.sqrt(disc)) / 2);
      } else {
        final real = -p / 2;
        final imag = math.sqrt(-disc) / 2;
        return 'x₁ = ${r1.toStringAsPrecision(6)}, x₂ = ${real.toStringAsPrecision(6)} + ${imag.toStringAsPrecision(6)}i, x₃ = ${real.toStringAsPrecision(6)} - ${imag.toStringAsPrecision(6)}i';
      }
    }
    if (roots.length >= 3) {
      return 'x₁ = ${roots[0].toStringAsPrecision(6)}, x₂ = ${roots[1].toStringAsPrecision(6)}, x₃ = ${roots[2].toStringAsPrecision(6)}';
    }
    return 'لم يتم العثور على جذور';
  }

  static String solveSystem2(double a1, double b1, double c1, double a2, double b2, double c2) {
    final det = a1 * b2 - a2 * b1;
    if (det == 0) return 'نظام غير قابل للحل (المحدد = 0)';
    final x = (c1 * b2 - c2 * b1) / det;
    final y = (a1 * c2 - a2 * c1) / det;
    return 'x = ${x.toStringAsPrecision(10)}, y = ${y.toStringAsPrecision(10)}';
  }

  static String solveSystem3(
      double a1, double b1, double c1, double d1,
      double a2, double b2, double c2, double d2,
      double a3, double b3, double c3, double d3) {
    final det = a1 * (b2 * c3 - b3 * c2) - b1 * (a2 * c3 - a3 * c2) + c1 * (a2 * b3 - a3 * b2);
    if (det == 0) return 'نظام غير قابل للحل (المحدد = 0)';
    final detX = d1 * (b2 * c3 - b3 * c2) - b1 * (d2 * c3 - d3 * c2) + c1 * (d2 * b3 - d3 * b2);
    final detY = a1 * (d2 * c3 - d3 * c2) - d1 * (a2 * c3 - a3 * c2) + c1 * (a2 * d3 - a3 * d2);
    final detZ = a1 * (b2 * d3 - b3 * d2) - b1 * (a2 * d3 - a3 * d2) + d1 * (a2 * b3 - a3 * b2);
    final x = detX / det;
    final y = detY / det;
    final z = detZ / det;
    return 'x = ${x.toStringAsPrecision(10)}, y = ${y.toStringAsPrecision(10)}, z = ${z.toStringAsPrecision(10)}';
  }

  static List<List<double>> parseMatrix(List<List<String>> matrix) {
    return matrix.map((row) => row.map((s) => double.tryParse(s) ?? 0).toList()).toList();
  }

  static String formatMatrix(List<List<double>> matrix) {
    return matrix.map((row) => '[ ${row.map((v) => v.toStringAsPrecision(6)).join('  ')} ]').join('\n');
  }

  static List<List<double>> addMatrices(List<List<double>> a, List<List<double>> b) {
    return List.generate(3, (i) => List.generate(3, (j) => a[i][j] + b[i][j]));
  }

  static List<List<double>> multiplyMatrices(List<List<double>> a, List<List<double>> b) {
    final result = List.generate(3, (i) => List.generate(3, (j) => 0.0));
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        for (int k = 0; k < 3; k++) {
          result[i][j] += a[i][k] * b[k][j];
        }
      }
    }
    return result;
  }

  static double determinant3x3(List<List<double>> m) {
    return m[0][0] * (m[1][1] * m[2][2] - m[2][1] * m[1][2]) -
        m[0][1] * (m[1][0] * m[2][2] - m[2][0] * m[1][2]) +
        m[0][2] * (m[1][0] * m[2][1] - m[2][0] * m[1][1]);
  }

  static List<List<double>> inverse3x3(List<List<double>> m) {
    final det = determinant3x3(m);
    if (det == 0) return [];
    final adj = List.generate(3, (i) => List.generate(3, (j) => 0.0));
    adj[0][0] = (m[1][1] * m[2][2] - m[2][1] * m[1][2]);
    adj[0][1] = -(m[1][0] * m[2][2] - m[2][0] * m[1][2]);
    adj[0][2] = (m[1][0] * m[2][1] - m[2][0] * m[1][1]);
    adj[1][0] = -(m[0][1] * m[2][2] - m[2][1] * m[0][2]);
    adj[1][1] = (m[0][0] * m[2][2] - m[2][0] * m[0][2]);
    adj[1][2] = -(m[0][0] * m[2][1] - m[2][0] * m[0][1]);
    adj[2][0] = (m[0][1] * m[1][2] - m[1][1] * m[0][2]);
    adj[2][1] = -(m[0][0] * m[1][2] - m[1][0] * m[0][2]);
    adj[2][2] = (m[0][0] * m[1][1] - m[1][0] * m[0][1]);
    return List.generate(3, (i) => List.generate(3, (j) => adj[j][i] / det));
  }

  static List<List<double>> transposeMatrix(List<List<double>> m) {
    return List.generate(3, (i) => List.generate(3, (j) => m[j][i]));
  }

  static List<double> parseVector(String x, String y, String z) {
    return [double.tryParse(x) ?? 0, double.tryParse(y) ?? 0, double.tryParse(z) ?? 0];
  }

  static String formatVector(List<double> v) {
    return '(${v.map((e) => e.toStringAsPrecision(6)).join(', ')})';
  }

  static List<double> addVectors(List<double> u, List<double> v) =>
      [u[0] + v[0], u[1] + v[1], u[2] + v[2]];

  static List<double> subVectors(List<double> u, List<double> v) =>
      [u[0] - v[0], u[1] - v[1], u[2] - v[2]];

  static double dotVectors(List<double> u, List<double> v) =>
      u[0] * v[0] + u[1] * v[1] + u[2] * v[2];

  static List<double> crossVectors(List<double> u, List<double> v) => [
    u[1] * v[2] - u[2] * v[1],
    u[2] * v[0] - u[0] * v[2],
    u[0] * v[1] - u[1] * v[0]
  ];

  static double magnitude(List<double> u) =>
      math.sqrt(u[0] * u[0] + u[1] * u[1] + u[2] * u[2]);
}