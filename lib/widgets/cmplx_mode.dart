import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class CmplxModeWidget extends StatefulWidget {
  final CalculatorState state;
  const CmplxModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<CmplxModeWidget> createState() => _CmplxModeWidgetState();
}

class _CmplxModeWidgetState extends State<CmplxModeWidget> {
  late TextEditingController z1Controller;
  late TextEditingController z2Controller;

  @override
  void initState() {
    super.initState();
    z1Controller = TextEditingController(text: widget.state.cmplxZ1);
    z2Controller = TextEditingController(text: widget.state.cmplxZ2);
  }

  @override
  void dispose() {
    z1Controller.dispose();
    z2Controller.dispose();
    super.dispose();
  }

  void _calculate(String op) {
    final c1 = MathUtils.parseComplex(z1Controller.text);
    final c2 = MathUtils.parseComplex(z2Controller.text);
    if (c1 == null || c2 == null) {
      widget.state.setCmplxResult('خطأ في الصيغة');
      return;
    }
    ComplexNumber result;
    switch (op) {
      case 'add':
        result = c1 + c2;
        break;
      case 'sub':
        result = c1 - c2;
        break;
      case 'mul':
        result = c1 * c2;
        break;
      case 'div':
        if (c2.abs() == 0) {
          widget.state.setCmplxResult('قسمة على صفر');
          return;
        }
        result = c1 / c2;
        break;
      case 'conj':
        result = c1.conjugate();
        break;
      case 'abs':
        widget.state.setCmplxResult('|z| = ${c1.abs().toStringAsPrecision(10)}');
        return;
      case 'arg':
        widget.state.setCmplxResult('arg = ${(c1.arg() * 180 / 3.14159).toStringAsPrecision(6)}°');
        return;
      case 'polar':
        final r = c1.abs();
        final th = c1.arg() * 180 / 3.14159;
        widget.state.setCmplxResult('${r.toStringAsPrecision(6)}∠${th.toStringAsPrecision(6)}°');
        return;
      default:
        return;
    }
    widget.state.setCmplxResult(MathUtils.formatComplex(result));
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
            '🔢 الأعداد المركبة (a+bi)',
            style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _buildInputRow('z₁', z1Controller),
          _buildInputRow('z₂', z2Controller),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              _buildOpButton('+', 'add'),
              _buildOpButton('−', 'sub'),
              _buildOpButton('×', 'mul'),
              _buildOpButton('÷', 'div'),
              _buildOpButton('مرافق', 'conj', color: const Color(0xFFF39C12)),
              _buildOpButton('مقياس', 'abs', color: const Color(0xFFF39C12)),
              _buildOpButton('سعة', 'arg', color: const Color(0xFFF39C12)),
              _buildOpButton('قطبي', 'polar', color: const Color(0xFFF39C12)),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.state.cmplxResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF0B141E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                widget.state.cmplxResult,
                style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 16),
                textAlign: TextAlign.center,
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
          SizedBox(
            width: 30,
            child: Text(label, style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 14)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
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
          ),
        ],
      ),
    );
  }

  Widget _buildOpButton(String label, String op, {Color? color}) {
    return ElevatedButton(
      onPressed: () => _calculate(op),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? const Color(0xFF2ECC71),
        foregroundColor: const Color(0xFF141F2B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        minimumSize: const Size(60, 36),
      ),
      child: Text(label),
    );
  }
}