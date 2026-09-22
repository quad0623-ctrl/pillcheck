import 'package:flutter/material.dart';
import 'package:pillcheck/theme/app_colors.dart';

class ConfidenceBar extends StatelessWidget {
  const ConfidenceBar({super.key, required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    final pct = score.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Container(
              height: 6,
              width: constraints.maxWidth,
              decoration: BoxDecoration(
                color: AppColors.line.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              height: 6,
              width: constraints.maxWidth * pct,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        );
      },
    );
  }
}
