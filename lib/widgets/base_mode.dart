import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/math_utils.dart';

class BaseModeWidget extends StatefulWidget {
  final CalculatorState state;
  const BaseModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<BaseModeWidget> createState() => _BaseModeWidgetState();
}

class _BaseModeWidgetState extends State<BaseModeWidget> {
  final TextEditingController inputController = TextEditingController();
  int fromBase = 10;

  @override
  void initState() {
    super.initState();
    inputController.text = widget.state.baseInput;
    fromBase = widget.state.baseFrom;
  }

  void _convert() {
    final input = inputController.text.trim();
    if (input.isEmpty) return;
    try {
      final dec = MathUtils.fromBase(input, fromBase);
      widget.state.setBaseResults(
        dec.toString(),
        MathUtils.toBase(dec, 2),
        MathUtils.toBase(dec, 8),
        MathUtils.toBase(dec, 16),
      );
    } catch (e) {
      widget.state.setBaseResults('خطأ', 'خطأ', 'خطأ', 'خطأ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('🔢 تحويل الأنظمة (DEC, BIN, OCT, HEX)', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(flex: 2, child: TextField(controller: inputController, style: const TextStyle(color: Colors.white, fontSize: 16), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)))),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: fromBase,
                dropdownColor: const Color(0xFF0B141E),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 10, child: Text('DEC')),
                  DropdownMenuItem(value: 2, child: Text('BIN')),
                  DropdownMenuItem(value: 8, child: Text('OCT')),
                  DropdownMenuItem(value: 16, child: Text('HEX')),
                ],
                onChanged: (value) { setState(() => fromBase = value!); },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _convert, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('تحويل'))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(color: const Color(0xFF0B141E), borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildResultItem('DEC', widget.state.baseDec),
                _buildResultItem('BIN', widget.state.baseBin),
                _buildResultItem('OCT', widget.state.baseOct),
                _buildResultItem('HEX', widget.state.baseHex),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF7F93A8), fontSize: 12)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }
}