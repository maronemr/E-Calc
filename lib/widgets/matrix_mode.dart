import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class MatrixModeWidget extends StatefulWidget {
  final CalculatorState state;
  const MatrixModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<MatrixModeWidget> createState() => _MatrixModeWidgetState();
}

class _MatrixModeWidgetState extends State<MatrixModeWidget> {
  late List<List<TextEditingController>> _controllersA;
  late List<List<TextEditingController>> _controllersB;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _controllersA = widget.state.matrixA.map((row) => row.map((val) => TextEditingController(text: val)).toList()).toList();
    _controllersB = widget.state.matrixB.map((row) => row.map((val) => TextEditingController(text: val)).toList()).toList();
  }

  List<List<double>> _getMatrixA() {
    return _controllersA.map((row) => row.map((c) => double.tryParse(c.text) ?? 0).toList()).toList();
  }

  List<List<double>> _getMatrixB() {
    return _controllersB.map((row) => row.map((c) => double.tryParse(c.text) ?? 0).toList()).toList();
  }

  void _calculate(String op) {
    final a = _getMatrixA();
    final b = _getMatrixB();
    List<List<double>> result;
    try {
      switch (op) {
        case 'add': result = MathUtils.addMatrices(a, b); break;
        case 'mul': result = MathUtils.multiplyMatrices(a, b); break;
        case 'det': widget.state.setMatrixResult('محدد A = ${MathUtils.determinant3x3(a).toStringAsPrecision(6)}'); return;
        case 'inv':
          result = MathUtils.inverse3x3(a);
          if (result.isEmpty) { widget.state.setMatrixResult('المصفوفة غير قابلة للعكس'); return; }
          break;
        case 'trans': result = MathUtils.transposeMatrix(a); break;
        default: return;
      }
      widget.state.setMatrixResult(MathUtils.formatMatrix(result));
    } catch (e) { widget.state.setMatrixResult('خطأ: ${e.toString()}'); }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('🧮 مصفوفات 3×3', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Column(children: [const Text('A', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12)), ..._buildMatrixGrid(_controllersA)])),
              const SizedBox(width: 8),
              Expanded(child: Column(children: [const Text('B', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12)), ..._buildMatrixGrid(_controllersB)])),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4, runSpacing: 4,
            children: [
              _buildOpButton('A+B', 'add', const Color(0xFFF39C12)),
              _buildOpButton('A×B', 'mul', const Color(0xFFF39C12)),
              _buildOpButton('محدد A', 'det', const Color(0xFFF39C12)),
              _buildOpButton('معكوس A', 'inv', const Color(0xFFF39C12)),
              _buildOpButton('منقول A', 'trans', const Color(0xFFF39C12)),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.state.matrixResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFF0B141E), borderRadius: BorderRadius.circular(14)),
              child: Text(widget.state.matrixResult, style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 16), textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildMatrixGrid(List<List<TextEditingController>> matrix) {
    final widgets = <Widget>[];
    for (int i = 0; i < 3; i++) {
      final row = <Widget>[];
      for (int j = 0; j < 3; j++) {
        row.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: TextField(
                controller: matrix[i][j],
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
                decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(vertical: 4)),
              ),
            ),
          ),
        );
      }
      widgets.add(Row(children: row));
    }
    return widgets;
  }

  Widget _buildOpButton(String label, String op, Color color) {
    return ElevatedButton(
      onPressed: () => _calculate(op),
      style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), minimumSize: const Size(60, 36)),
      child: Text(label),
    );
  }
}