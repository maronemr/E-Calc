import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class StatModeWidget extends StatefulWidget {
  final CalculatorState state;
  const StatModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<StatModeWidget> createState() => _StatModeWidgetState();
}

class _StatModeWidgetState extends State<StatModeWidget> {
  late TextEditingController dataController;

  @override
  void initState() {
    super.initState();
    dataController = TextEditingController(text: widget.state.statData);
  }

  @override
  void dispose() {
    dataController.dispose();
    super.dispose();
  }

  void _calculate(String op) {
    final data = MathUtils.parseData(dataController.text);
    if (data.isEmpty) {
      widget.state.setStatResult('لا توجد بيانات');
      return;
    }
    String result;
    switch (op) {
      case 'mean':
        result = 'المتوسط = ${MathUtils.mean(data).toStringAsPrecision(10)}';
        break;
      case 'sd':
        result = 'الانحراف المعياري = ${MathUtils.stdDev(data).toStringAsPrecision(10)}';
        break;
      case 'sum':
        result = 'المجموع = ${MathUtils.sum(data).toStringAsPrecision(10)}';
        break;
      case 'n':
        result = 'العدد = ${MathUtils.count(data)}';
        break;
      case 'linreg':
        result = MathUtils.linearRegression(data);
        break;
      default:
        return;
    }
    widget.state.setStatResult(result);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A38),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            '📊 الإحصاء (بيانات مفصولة بفواصل)',
            style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: dataController,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF0B141E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              _buildOpButton('المتوسط', 'mean', const Color(0xFFF39C12)),
              _buildOpButton('انحراف', 'sd', const Color(0xFFF39C12)),
              _buildOpButton('المجموع', 'sum', const Color(0xFFF39C12)),
              _buildOpButton('العدد', 'n', const Color(0xFFF39C12)),
              _buildOpButton('انحدار خطي', 'linreg', const Color(0xFF2ECC71)),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.state.statResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF0B141E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                widget.state.statResult,
                style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOpButton(String label, String op, Color color) {
    return ElevatedButton(
      onPressed: () => _calculate(op),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: const Color(0xFF141F2B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        minimumSize: const Size(60, 36),
      ),
      child: Text(label),
    );
  }
}