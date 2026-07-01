import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ConfidenceRing extends StatelessWidget {
  const ConfidenceRing({super.key, required this.confidence, this.size = 76});

  final double confidence;
  final double size;

  Color get color {
    if (confidence >= 80) return AppColors.success;
    if (confidence >= 60) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: (confidence / 100).clamp(0, 1)),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 7,
                color: color,
                backgroundColor: color.withValues(alpha: 0.16),
                strokeCap: StrokeCap.round,
              ),
              Text(
                '${confidence.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: color,
                  fontSize: size * 0.22,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
