import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class TableModeWidget extends StatefulWidget {
  final CalculatorState state;
  const TableModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<TableModeWidget> createState() => _TableModeWidgetState();
}

class _TableModeWidgetState extends State<TableModeWidget> {
  final TextEditingController fxController = TextEditingController();
  final TextEditingController startController = TextEditingController();
  final TextEditingController endController = TextEditingController();
  final TextEditingController pointsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fxController.text = widget.state.tableFx;
    startController.text = widget.state.tableStart.toString();
    endController.text = widget.state.tableEnd.toString();
    pointsController.text = widget.state.tablePoints.toString();
  }

  void _generateTable() {
    final fx = fxController.text;
    final start = double.tryParse(startController.text) ?? 0;
    final end = double.tryParse(endController.text) ?? 5;
    final points = int.tryParse(pointsController.text) ?? 6;
    if (points < 2) { widget.state.setTableResult('يجب أن يكون عدد النقاط على الأقل 2'); return; }
    final step = (end - start) / (points - 1);
    final rows = <String>[];
    for (int i = 0; i < points; i++) {
      final x = start + i * step;
      final result = MathUtils.evaluate(fx.replaceAll('x', x.toString()));
      final y = result != null ? MathUtils.formatResult(result) : 'خطأ';
      rows.add('${x.toStringAsPrecision(6)} | $y');
    }
    widget.state.setTableResult(rows.join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('📈 جدول قيم الدالة f(x)', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _buildInputRow('f(x)', fxController),
          _buildInputRow('من', startController),
          _buildInputRow('إلى', endController),
          _buildInputRow('نقاط', pointsController),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _generateTable, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('إنشاء الجدول'))),
          const SizedBox(height: 8),
          if (widget.state.tableResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 150),
              decoration: BoxDecoration(color: const Color(0xFF0B141E), borderRadius: BorderRadius.circular(14)),
              child: SingleChildScrollView(
                child: Text(widget.state.tableResult, style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 14, fontFamily: 'monospace'), textAlign: TextAlign.center),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInputRow(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(label, style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 14))),
          Expanded(child: TextField(controller: controller, style: const TextStyle(color: Colors.white, fontSize: 16), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)))),
        ],
      ),
    );
  }
}