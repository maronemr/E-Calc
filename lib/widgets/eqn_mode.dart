import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class EqnModeWidget extends StatefulWidget {
  final CalculatorState state;
  const EqnModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<EqnModeWidget> createState() => _EqnModeWidgetState();
}

class _EqnModeWidgetState extends State<EqnModeWidget> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _buildControllers();
  }

  void _buildControllers() {
    final fields = _getFieldNames(widget.state.eqnSubMode);
    for (var key in fields) {
      _controllers[key] = TextEditingController(text: widget.state.eqnInputs[key] ?? '');
    }
  }

  List<String> _getFieldNames(EqnSubMode mode) {
    switch (mode) {
      case EqnSubMode.quad: return ['a', 'b', 'c'];
      case EqnSubMode.cubic: return ['a', 'b', 'c', 'd'];
      case EqnSubMode.sys2: return ['a1', 'b1', 'c1', 'a2', 'b2', 'c2'];
      case EqnSubMode.sys3: return ['a1', 'b1', 'c1', 'd1', 'a2', 'b2', 'c2', 'd2', 'a3', 'b3', 'c3', 'd3'];
    }
  }

  void _solve() {
    final mode = widget.state.eqnSubMode;
    String result = '';
    try {
      switch (mode) {
        case EqnSubMode.quad:
          final a = double.tryParse(_controllers['a']!.text) ?? 0;
          final b = double.tryParse(_controllers['b']!.text) ?? 0;
          final c = double.tryParse(_controllers['c']!.text) ?? 0;
          result = MathUtils.solveQuadratic(a, b, c);
          break;
        case EqnSubMode.cubic:
          final a = double.tryParse(_controllers['a']!.text) ?? 0;
          final b = double.tryParse(_controllers['b']!.text) ?? 0;
          final c = double.tryParse(_controllers['c']!.text) ?? 0;
          final d = double.tryParse(_controllers['d']!.text) ?? 0;
          result = MathUtils.solveCubic(a, b, c, d);
          break;
        case EqnSubMode.sys2:
          final a1 = double.tryParse(_controllers['a1']!.text) ?? 0;
          final b1 = double.tryParse(_controllers['b1']!.text) ?? 0;
          final c1 = double.tryParse(_controllers['c1']!.text) ?? 0;
          final a2 = double.tryParse(_controllers['a2']!.text) ?? 0;
          final b2 = double.tryParse(_controllers['b2']!.text) ?? 0;
          final c2 = double.tryParse(_controllers['c2']!.text) ?? 0;
          result = MathUtils.solveSystem2(a1, b1, c1, a2, b2, c2);
          break;
        case EqnSubMode.sys3:
          final a1 = double.tryParse(_controllers['a1']!.text) ?? 0;
          final b1 = double.tryParse(_controllers['b1']!.text) ?? 0;
          final c1 = double.tryParse(_controllers['c1']!.text) ?? 0;
          final d1 = double.tryParse(_controllers['d1']!.text) ?? 0;
          final a2 = double.tryParse(_controllers['a2']!.text) ?? 0;
          final b2 = double.tryParse(_controllers['b2']!.text) ?? 0;
          final c2 = double.tryParse(_controllers['c2']!.text) ?? 0;
          final d2 = double.tryParse(_controllers['d2']!.text) ?? 0;
          final a3 = double.tryParse(_controllers['a3']!.text) ?? 0;
          final b3 = double.tryParse(_controllers['b3']!.text) ?? 0;
          final c3 = double.tryParse(_controllers['c3']!.text) ?? 0;
          final d3 = double.tryParse(_controllers['d3']!.text) ?? 0;
          result = MathUtils.solveSystem3(a1, b1, c1, d1, a2, b2, c2, d2, a3, b3, c3, d3);
          break;
      }
    } catch (e) { result = 'خطأ في الإدخال'; }
    widget.state.setEqnResult(result);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('📐 حل المعادلات', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4, runSpacing: 4,
            children: [
              _buildSubButton('تربيعي', EqnSubMode.quad),
              _buildSubButton('تكعيبي', EqnSubMode.cubic),
              _buildSubButton('نظام 2', EqnSubMode.sys2),
              _buildSubButton('نظام 3', EqnSubMode.sys3),
            ],
          ),
          const SizedBox(height: 8),
          ..._buildInputFields(),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _solve, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('حل'))),
          const SizedBox(height: 8),
          if (widget.state.eqnResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFF0B141E), borderRadius: BorderRadius.circular(14)),
              child: Text(widget.state.eqnResult, style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 16), textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  Widget _buildSubButton(String label, EqnSubMode mode) {
    final isActive = widget.state.eqnSubMode == mode;
    return ElevatedButton(
      onPressed: () { widget.state.setEqnSubMode(mode); _controllers.clear(); _buildControllers(); setState(() {}); },
      style: ElevatedButton.styleFrom(backgroundColor: isActive ? const Color(0xFFF39C12) : const Color(0xFF1F3140), foregroundColor: isActive ? const Color(0xFF141F2B) : const Color(0xFF8BB9E0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), minimumSize: const Size(60, 32)),
      child: Text(label),
    );
  }

  List<Widget> _buildInputFields() {
    final fields = _getFieldNames(widget.state.eqnSubMode);
    final widgets = <Widget>[];
    for (var key in fields) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(width: 30, child: Text(key, style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 14))),
              Expanded(child: TextField(controller: _controllers[key]!, style: const TextStyle(color: Colors.white, fontSize: 16), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)))),
            ],
          ),
        ),
      );
    }
    return widgets;
  }
}