import 'package:flutter/material.dart';

/// Custom themed button that adapts to the selected disguise theme.
/// Works identically across all themes — only appearance changes.
class NeonButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isRecording;
  final Color primaryColor;
  final Color backgroundColor;

  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isRecording = false,
    this.primaryColor = const Color(0xFF00FFFF),
    this.backgroundColor = const Color(0xCC151525),
  });

  @override
  Widget build(BuildContext context) {
    final color = isRecording ? Colors.redAccent : primaryColor;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(100),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          side: BorderSide(color: color, width: 2),
          backgroundColor: backgroundColor,
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        onPressed: onPressed,
        child: Text(
          isRecording ? "RECORDING..." : label.toUpperCase(),
          style: TextStyle(
            color: isRecording ? Colors.redAccent : color,
          ),
        ),
      ),
    );
  }
}
