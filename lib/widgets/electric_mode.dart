import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/utils/resistance_parser.dart';

class ElectricModeWidget extends StatefulWidget {
  final CalculatorState state;
  const ElectricModeWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<ElectricModeWidget> createState() => _ElectricModeWidgetState();
}

class _ElectricModeWidgetState extends State<ElectricModeWidget> {
  final List<TextEditingController> _seriesControllers = [];
  final List<TextEditingController> _parallelControllers = [];
  final TextEditingController _dsR12Controller = TextEditingController();
  final TextEditingController _dsR23Controller = TextEditingController();
  final TextEditingController _dsR31Controller = TextEditingController();
  final TextEditingController _sdR1Controller = TextEditingController();
  final TextEditingController _sdR2Controller = TextEditingController();
  final TextEditingController _sdR3Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _seriesControllers.clear();
    for (var val in widget.state.seriesResistors) {
      final controller = TextEditingController(text: val);
      controller.addListener(() => _updateSeries());
      _seriesControllers.add(controller);
    }
    _parallelControllers.clear();
    for (var val in widget.state.parallelResistors) {
      final controller = TextEditingController(text: val);
      controller.addListener(() => _updateParallel());
      _parallelControllers.add(controller);
    }
    _dsR12Controller.text = widget.state.dsR12;
    _dsR23Controller.text = widget.state.dsR23;
    _dsR31Controller.text = widget.state.dsR31;
    _sdR1Controller.text = widget.state.sdR1;
    _sdR2Controller.text = widget.state.sdR2;
    _sdR3Controller.text = widget.state.sdR3;
  }

  void _updateSeries() {
    final values = _seriesControllers.map((c) => c.text).toList();
    widget.state.updateSeriesResistors(values);
    _calcSeries();
  }

  void _updateParallel() {
    final values = _parallelControllers.map((c) => c.text).toList();
    widget.state.updateParallelResistors(values);
    _calcParallel();
  }

  void _calcSeries() {
    double sum = 0;
    bool hasError = false;
    for (var controller in _seriesControllers) {
      final val = ResistanceParser.parse(controller.text);
      if (val == null) { hasError = true; break; }
      sum += val;
    }
    if (hasError || _seriesControllers.isEmpty) {
      widget.state.setElectricResult('⚠️ خطأ في الإدخال');
      return;
    }
    widget.state.setElectricResult('Rₘ = ${ResistanceParser.formatResult(sum)}');
  }

  void _calcParallel() {
    double sumInv = 0;
    bool hasError = false;
    for (var controller in _parallelControllers) {
      final val = ResistanceParser.parse(controller.text);
      if (val == null || val == 0) { hasError = true; break; }
      sumInv += 1 / val;
    }
    if (hasError || _parallelControllers.isEmpty || sumInv == 0) {
      widget.state.setElectricResult('⚠️ خطأ في الإدخال');
      return;
    }
    final req = 1 / sumInv;
    widget.state.setElectricResult('Rₘ = ${ResistanceParser.formatResult(req)}');
  }

  void _calcDeltaStar() {
    final r12 = ResistanceParser.parse(_dsR12Controller.text);
    final r23 = ResistanceParser.parse(_dsR23Controller.text);
    final r31 = ResistanceParser.parse(_dsR31Controller.text);
    if (r12 == null || r23 == null || r31 == null) {
      widget.state.setElectricResult('⚠️ خطأ في الإدخال');
      return;
    }
    final sum = r12 + r23 + r31;
    if (sum == 0) {
      widget.state.setElectricResult('⚠️ قسمة على صفر');
      return;
    }
    final R1 = (r12 * r31) / sum;
    final R2 = (r12 * r23) / sum;
    final R3 = (r23 * r31) / sum;
    widget.state.setElectricResult(
        'R₁=${ResistanceParser.formatResultNoUnit(R1)}Ω, R₂=${ResistanceParser.formatResultNoUnit(R2)}Ω, R₃=${ResistanceParser.formatResultNoUnit(R3)}Ω'
    );
  }

  void _calcStarDelta() {
    final r1 = ResistanceParser.parse(_sdR1Controller.text);
    final r2 = ResistanceParser.parse(_sdR2Controller.text);
    final r3 = ResistanceParser.parse(_sdR3Controller.text);
    if (r1 == null || r2 == null || r3 == null) {
      widget.state.setElectricResult('⚠️ خطأ في الإدخال');
      return;
    }
    if (r1 == 0 || r2 == 0 || r3 == 0) {
      widget.state.setElectricResult('⚠️ قسمة على صفر');
      return;
    }
    final R12 = r1 + r2 + (r1 * r2) / r3;
    final R23 = r2 + r3 + (r2 * r3) / r1;
    final R31 = r3 + r1 + (r3 * r1) / r2;
    widget.state.setElectricResult(
        'R₁₂=${ResistanceParser.formatResultNoUnit(R12)}Ω, R₂₃=${ResistanceParser.formatResultNoUnit(R23)}Ω, R₃₁=${ResistanceParser.formatResultNoUnit(R31)}Ω'
    );
  }

  void _addSeriesResistor() {
    final controller = TextEditingController(text: '10k');
    controller.addListener(() => _updateSeries());
    setState(() {
      _seriesControllers.add(controller);
    });
    _updateSeries();
  }

  void _removeSeriesResistor(int index) {
    if (_seriesControllers.length <= 1) return;
    setState(() {
      _seriesControllers.removeAt(index);
    });
    _updateSeries();
  }

  void _addParallelResistor() {
    final controller = TextEditingController(text: '10k');
    controller.addListener(() => _updateParallel());
    setState(() {
      _parallelControllers.add(controller);
    });
    _updateParallel();
  }

  void _removeParallelResistor(int index) {
    if (_parallelControllers.length <= 1) return;
    setState(() {
      _parallelControllers.removeAt(index);
    });
    _updateParallel();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _SubButton(label: '🔗 توالي', isActive: widget.state.electricSubMode == ElectricSubMode.series, onTap: () => widget.state.setElectricSubMode(ElectricSubMode.series)),
            _SubButton(label: '⚡ توازي', isActive: widget.state.electricSubMode == ElectricSubMode.parallel, onTap: () => widget.state.setElectricSubMode(ElectricSubMode.parallel)),
            _SubButton(label: '△→Y', isActive: widget.state.electricSubMode == ElectricSubMode.deltaStar, onTap: () => widget.state.setElectricSubMode(ElectricSubMode.deltaStar)),
            _SubButton(label: 'Y→△', isActive: widget.state.electricSubMode == ElectricSubMode.starDelta, onTap: () => widget.state.setElectricSubMode(ElectricSubMode.starDelta)),
          ],
        ),
        const SizedBox(height: 12),
        _buildContent(),
        if (widget.state.electricResult.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(color: const Color(0xFF0B141E), borderRadius: BorderRadius.circular(14)),
            child: Text(widget.state.electricResult, style: const TextStyle(color: Color(0xFFF0F9FF), fontSize: 16, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }

  Widget _buildContent() {
    switch (widget.state.electricSubMode) {
      case ElectricSubMode.series: return _buildSeriesContent();
      case ElectricSubMode.parallel: return _buildParallelContent();
      case ElectricSubMode.deltaStar: return _buildDeltaStarContent();
      case ElectricSubMode.starDelta: return _buildStarDeltaContent();
    }
  }

  Widget _buildSeriesContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('🔗 توالي', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12, fontWeight: FontWeight.w600)),
          const Text('Rₘ = R₁ + R₂ + R₃ + ...', style: TextStyle(color: Color(0xFFF1C40F), fontSize: 12)),
          const SizedBox(height: 8),
          ..._seriesControllers.asMap().entries.map((entry) {
            final index = entry.key;
            final controller = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 30, child: Text('R${index + 1}', style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 12))),
                  Expanded(child: TextField(controller: controller, style: const TextStyle(color: Colors.white, fontSize: 14), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)))),
                  IconButton(icon: const Icon(Icons.close, color: Color(0xFFE74C3C), size: 18), onPressed: () => _removeSeriesResistor(index)),
                ],
              ),
            );
          }),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _addSeriesResistor, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A4053), foregroundColor: const Color(0xFF8BB9E0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('➕ إضافة مقاومة'))),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _calcSeries, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('احسب Rₘ'))),
        ],
      ),
    );
  }

  Widget _buildParallelContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('⚡ توازي', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12, fontWeight: FontWeight.w600)),
          const Text('1/Rₘ = 1/R₁ + 1/R₂ + 1/R₃ + ...', style: TextStyle(color: Color(0xFFF1C40F), fontSize: 12)),
          const SizedBox(height: 8),
          ..._parallelControllers.asMap().entries.map((entry) {
            final index = entry.key;
            final controller = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 30, child: Text('R${index + 1}', style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 12))),
                  Expanded(child: TextField(controller: controller, style: const TextStyle(color: Colors.white, fontSize: 14), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)))),
                  IconButton(icon: const Icon(Icons.close, color: Color(0xFFE74C3C), size: 18), onPressed: () => _removeParallelResistor(index)),
                ],
              ),
            );
          }),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _addParallelResistor, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A4053), foregroundColor: const Color(0xFF8BB9E0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('➕ إضافة مقاومة'))),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _calcParallel, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('احسب Rₘ'))),
        ],
      ),
    );
  }

  Widget _buildDeltaStarContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('△ → Y', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12, fontWeight: FontWeight.w600)),
          const Text('R₁ = (R₁₂·R₃₁) / ΣR△', style: TextStyle(color: Color(0xFFF1C40F), fontSize: 11)),
          const SizedBox(height: 8),
          _buildResistorRow('R₁₂', _dsR12Controller),
          _buildResistorRow('R₂₃', _dsR23Controller),
          _buildResistorRow('R₃₁', _dsR31Controller),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _calcDeltaStar, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('حوّل إلى Y'))),
        ],
      ),
    );
  }

  Widget _buildStarDeltaContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A2A38), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('Y → △', style: TextStyle(color: Color(0xFF8BB9E0), fontSize: 12, fontWeight: FontWeight.w600)),
          const Text('R₁₂ = R₁ + R₂ + (R₁·R₂)/R₃', style: TextStyle(color: Color(0xFFF1C40F), fontSize: 11)),
          const SizedBox(height: 8),
          _buildResistorRow('R₁', _sdR1Controller),
          _buildResistorRow('R₂', _sdR2Controller),
          _buildResistorRow('R₃', _sdR3Controller),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _calcStarDelta, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: const Color(0xFF141F2B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('حوّل إلى △'))),
        ],
      ),
    );
  }

  Widget _buildResistorRow(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(label, style: const TextStyle(color: Color(0xFFB0C8DD), fontSize: 12))),
          Expanded(child: TextField(controller: controller, style: const TextStyle(color: Colors.white, fontSize: 14), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF0B141E), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)))),
        ],
      ),
    );
  }
}

class _SubButton extends StatelessWidget {
  final String label; final bool isActive; final VoidCallback onTap;
  const _SubButton({required this.label, required this.isActive, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFF39C12) : const Color(0xFF1F3140),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: const Color(0xFF0E161F), offset: const Offset(0, 2), blurRadius: 0)],
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: isActive ? const Color(0xFF141F2B) : const Color(0xFF8BB9E0), fontSize: 11, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}