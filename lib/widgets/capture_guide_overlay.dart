import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/ui/capture_frame_metrics.dart';

/// Center framing guide shown on the capture preview and in-app camera.
class CaptureGuideOverlay extends StatelessWidget {
  const CaptureGuideOverlay({
    super.key,
    this.showHint = true,
    this.borderOnly = false,
    this.dimOutside = false,
  });

  final bool showHint;
  final bool borderOnly;
  final bool dimOutside;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final frame = CaptureFrameMetrics.frameRectWithin(viewport);

        return Stack(
          fit: StackFit.expand,
          children: [
            if (dimOutside)
              CustomPaint(
                painter: _GuideScrimPainter(frame: frame),
                size: viewport,
              ),
            Positioned.fromRect(
              rect: frame,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    CaptureFrameMetrics.borderRadius,
                  ),
                  border: Border.all(
                    color: AppColors.accentBright,
                    width: CaptureFrameMetrics.borderWidth,
                  ),
                ),
                child: showHint && !borderOnly
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            AppLocalizations.of(context)!.guideFrameHint,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GuideScrimPainter extends CustomPainter {
  _GuideScrimPainter({required this.frame});

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final scrim = Path()..addRect(Offset.zero & size);
    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          frame,
          const Radius.circular(CaptureFrameMetrics.borderRadius),
        ),
      );
    final combined = Path.combine(PathOperation.difference, scrim, hole);
    canvas.drawPath(
      combined,
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _GuideScrimPainter oldDelegate) {
    return oldDelegate.frame != frame;
  }
}
