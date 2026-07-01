import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';
import 'package:e_calc/widgets/casio_button.dart';
import 'package:e_calc/widgets/casio_screen.dart';
import 'package:e_calc/widgets/mode_popup.dart';
import 'package:e_calc/widgets/electric_mode.dart';
import 'package:e_calc/widgets/cmplx_mode.dart';
import 'package:e_calc/widgets/stat_mode.dart';
import 'package:e_calc/widgets/base_mode.dart';
import 'package:e_calc/widgets/eqn_mode.dart';
import 'package:e_calc/widgets/matrix_mode.dart';
import 'package:e_calc/widgets/table_mode.dart';
import 'package:e_calc/widgets/vector_mode.dart';
import 'package:e_calc/utils/math_utils.dart';
import 'package:provider/provider.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  bool _showModePopup = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CalculatorState(),
      child: Consumer<CalculatorState>(
        builder: (context, state, _) {
          return Scaffold(
            backgroundColor: const Color(0xFF1E2C3A),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    CasioScreen(state: state),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _buildModeContent(state),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModeContent(CalculatorState state) {
    switch (state.currentMode) {
      case CalculatorMode.comp:
        return _buildCompButtons(state);
      case CalculatorMode.electric:
        return ElectricModeWidget(state: state);
      case CalculatorMode.cmplx:
        return CmplxModeWidget(state: state);
      case CalculatorMode.stat:
        return StatModeWidget(state: state);
      case CalculatorMode.base:
        return BaseModeWidget(state: state);
      case CalculatorMode.eqn:
        return EqnModeWidget(state: state);
      case CalculatorMode.matrix:
        return MatrixModeWidget(state: state);
      case CalculatorMode.table:
        return TableModeWidget(state: state);
      case CalculatorMode.vector:
        return VectorModeWidget(state: state);
      default:
        return const Center(child: Text('جاري التطوير...', style: TextStyle(color: Colors.white)));
    }
  }

  Widget _buildCompButtons(CalculatorState state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(children: [
            _buildButton('SHIFT', isShift: true, isActive: state.shiftActive, onPressed: state.toggleShift),
            _buildButton('ALPHA', isAlpha: true, isActive: state.alphaActive, onPressed: state.toggleAlpha),
            _buildButton('MODE', color: const Color(0xFFF39C12), textColor: const Color(0xFF1E2C3A), onPressed: () => setState(() => _showModePopup = true)),
            _buildButton('DEL', color: const Color(0xFFE74C3C), textColor: Colors.white, onPressed: state.backspace),
            _buildButton('AC', color: const Color(0xFFE74C3C), textColor: Colors.white, onPressed: state.clearAll),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildButton('SOLVE', shiftLabel: 'CALC', onPressed: () => state.appendToExpression('SOLVE(')),
            _buildButton('CALC', onPressed: () => state.appendToExpression('CALC(')),
            _buildButton('d/dx', shiftLabel: '∫dx', onPressed: () => state.appendToExpression('d/dx(')),
            _buildButton('x!', shiftLabel: 'x⁻¹', onPressed: () => state.appendToExpression('!')),
            _buildButton('Σ(', shiftLabel: 'Π', onPressed: () => state.appendToExpression('Σ(')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildButton('x²', shiftLabel: '√', onPressed: () => state.appendToExpression('x^2')),
            _buildButton('x³', shiftLabel: '∛', onPressed: () => state.appendToExpression('x^3')),
            _buildButton('x^y', shiftLabel: 'x√', onPressed: () => state.appendToExpression('^(')),
            _buildButton('log', shiftLabel: '10^x', onPressed: () => state.appendToExpression('log(')),
            _buildButton('ln', shiftLabel: 'e^x', onPressed: () => state.appendToExpression('ln(')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildButton('sin', shiftLabel: 'sin⁻¹', onPressed: () => state.appendToExpression('sin(')),
            _buildButton('cos', shiftLabel: 'cos⁻¹', onPressed: () => state.appendToExpression('cos(')),
            _buildButton('tan', shiftLabel: 'tan⁻¹', onPressed: () => state.appendToExpression('tan(')),
            _buildButton('(', onPressed: () => state.appendToExpression('(')),
            _buildButton(')', onPressed: () => state.appendToExpression(')')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildButton('M+', color: const Color(0xFF34495E), textColor: const Color(0xFFECF0F1), onPressed: state.memoryPlus),
            _buildButton('M−', color: const Color(0xFF34495E), textColor: const Color(0xFFECF0F1), onPressed: state.memoryMinus),
            _buildButton('MR', color: const Color(0xFF34495E), textColor: const Color(0xFFECF0F1), onPressed: state.memoryRecall),
            _buildButton('π', onPressed: () => state.appendToExpression('π')),
            _buildButton('e', onPressed: () => state.appendToExpression('e')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildNumberButton('7', state),
            _buildNumberButton('8', state),
            _buildNumberButton('9', state),
            _buildButton('÷', color: const Color(0xFFF1A33C), textColor: const Color(0xFF1E2C3A), onPressed: () => state.appendToExpression('÷')),
            _buildButton('×', color: const Color(0xFFF1A33C), textColor: const Color(0xFF1E2C3A), onPressed: () => state.appendToExpression('×')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildNumberButton('4', state),
            _buildNumberButton('5', state),
            _buildNumberButton('6', state),
            _buildButton('−', color: const Color(0xFFF1A33C), textColor: const Color(0xFF1E2C3A), onPressed: () => state.appendToExpression('−')),
            _buildButton('+', color: const Color(0xFFF1A33C), textColor: const Color(0xFF1E2C3A), onPressed: () => state.appendToExpression('+')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            _buildNumberButton('1', state),
            _buildNumberButton('2', state),
            _buildNumberButton('3', state),
            _buildButton('a/b', onPressed: state.insertFraction, fontSize: 14),
            _buildButton('ANS', onPressed: () => state.appendToExpression('ans')),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(flex: 2, child: _buildNumberButton('0', state)),
            _buildNumberButton('.', state),
            _buildButton('±', onPressed: state.toggleSign),
            _buildButton('=', color: const Color(0xFF2ECC71), textColor: const Color(0xFF1E2C3A), fontSize: 20, onPressed: () => _calculate(state)),
          ]),
        ],
      ),
    );
  }

  Widget _buildButton(String label, {String? shiftLabel, VoidCallback? onPressed, Color? color, Color? textColor, double? fontSize, bool isShift = false, bool isAlpha = false, bool isActive = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: CasioButton(
          mainLabel: label,
          shiftLabel: shiftLabel,
          onPressed: onPressed ?? () {},
          color: color,
          fontSize: fontSize,
          isShift: isShift,
          isAlpha: isAlpha,
          isActive: isActive,
        ),
      ),
    );
  }

  Widget _buildNumberButton(String label, CalculatorState state) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: CasioButton(
          mainLabel: label,
          onPressed: () => state.appendToExpression(label),
          color: const Color(0xFF3A4D62),
        ),
      ),
    );
  }

  void _calculate(CalculatorState state) {
    final result = MathUtils.evaluate(state.expression);
    if (result == null) {
      state.setResult('خطأ');
    } else {
      state.setResult(MathUtils.formatResult(result));
      state.lastAnswer = result;
    }
    state.setExpression('');
  }
}