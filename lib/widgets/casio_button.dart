import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CasioButton extends StatelessWidget {
  final String mainLabel;
  final String? shiftLabel;
  final String? alphaLabel;
  final VoidCallback onPressed;
  final Color? color;
  final double? fontSize;
  final bool isShift;
  final bool isAlpha;
  final bool isActive;

  const CasioButton({
    Key? key,
    required this.mainLabel,
    this.shiftLabel,
    this.alphaLabel,
    required this.onPressed,
    this.color,
    this.fontSize,
    this.isShift = false,
    this.isAlpha = false,
    this.isActive = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          onPressed();
        },
        child: Container(
          decoration: BoxDecoration(
            color: color ?? const Color(0xFF2F4053),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF121C26),
                offset: const Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (shiftLabel != null)
                Text(
                  shiftLabel!,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFFF1C40F),
                    fontWeight: FontWeight.bold,
                    height: 0.8,
                  ),
                )
              else
                const SizedBox(height: 12),
              Text(
                mainLabel,
                style: TextStyle(
                  fontSize: fontSize ?? 14,
                  color: isShift || isAlpha ? Colors.white : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (alphaLabel != null)
                Text(
                  alphaLabel!,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFFE74C3C),
                    fontWeight: FontWeight.bold,
                    height: 0.8,
                  ),
                )
              else
                const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}