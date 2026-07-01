import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class VectorModeWidget extends StatefulWidget {
  final CalculatorState state;
  const VectorModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<VectorModeWidget> createState() => _VectorModeWidgetState();
}

class _VectorModeWidgetState extends State<VectorModeWidget> {
  final TextEditingController u1Controller = TextEditingController();
  final TextEditingController u2Controller = TextEditingController();
  final TextEditingController u3Controller = TextEditingController();
  final TextEditingController v1Controller = TextEditingController();
  final TextEditingController v2Controller = TextEditingController();
  final TextEditingController v3Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    u1Controller.text = widget.state.vecU1;
    u2Controller.text = widget.state.vecU2;
    u3Controller.text = widget.state.vecU3;
    v1Controller.text = widget.state.vecV1;
    v2Controller.text = widget.state.vecV2;
    v3Controller.text = widget.state.vecV3;
  }

  void _calculate(String op) {
    final u = MathUtils.parseVector(u1Controller.text, u2Controller.text, u3Controller.text);
    final v = MathUtils.parseVector(v1Controller.text, v2Controller.text, v3Controller.text);
    dynamic result;
    switch (op) {
      case 'add': result = MathUtils.addVectors(u, v); break;
      case 'sub': result = MathUtils.subVectors(u, v); break;
      case 'dot': result = MathUtils.dotVectors(u, v); break;
      case 'cross': result = MathUtils.crossVectors(u, v); break;
      case 'mag': result = MathUtils.magnitude(u); break;
      default: return;
    }
    if (result is double) { widget.state.setVecResult(result.toStringAsPrecision(10)); }
    else if (result is List<double>) { widget.state.setVecResult(MathUtils.formatVector(result)); }
    else { widget.state.setVecResult('خطأ'); }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('➡️ عمليات المتجهات (x,y,z)', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Column(children: [const Text('u', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12)), _buildVecInput('x', u1Controller), _buildVecInput('y', u2Controller), _buildVecInput('z', u3Controller)])),
              const SizedBox(width: 8),
              Expanded(child: Column(children: [const Text('v', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12)), _buildVecInput('x', v1Controller), _buildVecInput('y', v2Controller), _buildVecInput('z', v3Controller)])),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4, runSpacing: 4,
            children: [
              _buildOpButton('u+v', 'add', const Color(0xFFF39C12)),
              _buildOpButton('u−v', 'sub', const Color(0xFFF39C12)),
              _buildOpButton('ضرب قياسي', 'dot', const Color(0xFFF39C12)),
              _buildOpButton('ضرب اتجاهي', 'cross', const Color(0xFFF39C12)),
              _buildOpButton('مقدار u', 'mag', const Color(0xFFF39C12)),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.state.vecResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFF0B141E), borderRadius: BorderRadius.circular(14)),
              child: Text(widget.state.vecResult, style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 16), textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  Widget _buildVecInput(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 20, child: Text(label, style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 12))),
          Expanded(child: TextField(controller: controller, style: const TextStyle(color: Colors.white, fontSize: 16), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4)))),
        ],
      ),
    );
  }

  Widget _buildOpButton(String label, String op, Color color) {
    return ElevatedButton(
      onPressed: () => _calculate(op),
      style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), minimumSize: const Size(60, 36)),
      child: Text(label),
    );
  }
}