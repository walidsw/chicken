import 'package:flutter/material.dart';
import '../core/theme.dart';

class VideoProgress extends StatelessWidget {
  final double progress;
  final String timer;

  const VideoProgress({
    super.key,
    required this.progress,
    required this.timer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          timer,
          style: const TextStyle(
            color: AppTheme.neonPink,
            fontSize: 20,
            fontFamily: 'Courier',
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: AppTheme.surface,
          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.neonPink),
          minHeight: 10,
        ),
      ],
    );
  }
}
