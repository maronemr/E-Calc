import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';

class ModePopup extends StatelessWidget {
  final CalculatorState state;
  final VoidCallback onClose;

  const ModePopup({Key? key, required this.state, required this.onClose}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1E2C3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModeItem(label: 'COMP (حسابات)', mode: CalculatorMode.comp, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.comp); onClose(); }),
            _ModeItem(label: 'CMPLX (مركبات)', mode: CalculatorMode.cmplx, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.cmplx); onClose(); }),
            _ModeItem(label: 'STAT (إحصاء)', mode: CalculatorMode.stat, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.stat); onClose(); }),
            _ModeItem(label: 'BASE‑N (أنظمة)', mode: CalculatorMode.base, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.base); onClose(); }),
            _ModeItem(label: 'EQN (معادلات)', mode: CalculatorMode.eqn, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.eqn); onClose(); }),
            _ModeItem(label: 'MATRIX (مصفوفات)', mode: CalculatorMode.matrix, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.matrix); onClose(); }),
            _ModeItem(label: 'TABLE (جدول)', mode: CalculatorMode.table, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.table); onClose(); }),
            _ModeItem(label: 'VECTOR (متجهات)', mode: CalculatorMode.vector, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.vector); onClose(); }),
            _ModeItem(label: '⚡ ELECTRIC (كهرباء)', mode: CalculatorMode.electric, currentMode: state.currentMode, onTap: () { state.setMode(CalculatorMode.electric); onClose(); }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE74C3C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('إغلاق', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeItem extends StatelessWidget {
  final String label;
  final CalculatorMode mode;
  final CalculatorMode currentMode;
  final VoidCallback onTap;
  const _ModeItem({required this.label, required this.mode, required this.currentMode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = mode == currentMode;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFF39C12) : const Color(0xFF2A4053),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: const Color(0xFF0F1A26), offset: const Offset(0, 3), blurRadius: 0)],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? const Color(0xFF1E2C3A) : Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}