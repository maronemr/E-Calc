import 'package:flutter/material.dart';
import 'package:e_calc/models/calculator_state.dart';

class CasioScreen extends StatelessWidget {
  final CalculatorState state;

  const CasioScreen({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD4E0C4), Color(0xFFB8C8A8)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFF7A8A6A)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (state.shiftActive) _Indicator(label: 'SHIFT', active: true),
              if (state.alphaActive) _Indicator(label: 'A', active: true),
              if (state.hasMemory) _Indicator(label: 'M', active: true),
              _Indicator(label: state.isRadian ? 'RAD' : 'DEG', active: true),
            ],
          ),
          const SizedBox(height: 4),
          _ExpressionDisplay(expression: state.expression, showCursor: true),
          if (state.result.isNotEmpty)
            Text(
              state.result,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF0A120A)),
            ),
        ],
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  final String label;
  final bool active;
  const _Indicator({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF3D4D3A) : Colors.transparent,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: active ? const Color(0xFFD4E0C4) : Colors.transparent,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ExpressionDisplay extends StatefulWidget {
  final String expression;
  final bool showCursor;
  const _ExpressionDisplay({required this.expression, this.showCursor = true});

  @override
  State<_ExpressionDisplay> createState() => _ExpressionDisplayState();
}

class _ExpressionDisplayState extends State<_ExpressionDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      child: RichText(
        textAlign: TextAlign.right,
        text: TextSpan(
          style: const TextStyle(fontSize: 18, color: Color(0xFF1D2A1A), fontWeight: FontWeight.w500),
          children: _buildSpans(),
        ),
      ),
    );
  }

  List<TextSpan> _buildSpans() {
    final spans = <TextSpan>[];
    final text = widget.expression;
    if (text.isEmpty && widget.showCursor) {
      spans.add(_buildCursor());
      return spans;
    }
    spans.add(TextSpan(text: text));
    if (widget.showCursor) spans.add(_buildCursor());
    return spans;
  }

  TextSpan _buildCursor() {
    return TextSpan(
      text: '|',
      style: TextStyle(
        fontSize: 20,
        color: const Color(0xFF1D2A1A),
        fontWeight: FontWeight.bold,
        shadows: [Shadow(color: Colors.black.withOpacity(0.3), blurRadius: 2)],
      ),
    );
  }
}