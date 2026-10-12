import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/ui/pill_box_colors.dart';
import 'package:pillcheck/widgets/local_photo_image.dart';

/// Photo preview with server pill boxes mapped to the displayed image.
class PillPhotoWithBoxes extends StatefulWidget {
  const PillPhotoWithBoxes({
    super.key,
    required this.imagePath,
    required this.pills,
    this.emphasizedPillIndices = const {},
    this.serverImageWidth = 0,
    this.serverImageHeight = 0,
  });

  final String imagePath;
  final List<IdentifiedPill> pills;
  final Set<int> emphasizedPillIndices;

  /// When set, box pixels are mapped using server `image` size (API 0.11).
  final int serverImageWidth;
  final int serverImageHeight;

  @override
  State<PillPhotoWithBoxes> createState() => _PillPhotoWithBoxesState();
}

class _PillPhotoWithBoxesState extends State<PillPhotoWithBoxes> {
  Size? _imageSize;

  @override
  void initState() {
    super.initState();
    _loadSize();
  }

  @override
  void didUpdateWidget(covariant PillPhotoWithBoxes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _loadSize();
    }
  }

  Future<void> _loadSize() async {
    final bytes = await XFile(widget.imagePath).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    if (!mounted) return;
    var w = frame.image.width.toDouble();
    var h = frame.image.height.toDouble();
    if (widget.serverImageWidth > 0 && widget.serverImageHeight > 0) {
      w = widget.serverImageWidth.toDouble();
      h = widget.serverImageHeight.toDouble();
    }
    setState(() {
      _imageSize = Size(w, h);
    });
    frame.image.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final boxed = widget.pills.where((p) => p.box.length == 4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.yourPhotoLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppColors.accentSoft,
              border: Border.all(color: AppColors.line),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: _imageSize == null
                  ? const Center(child: CircularProgressIndicator())
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final container = constraints.biggest;
                        final fitted = applyBoxFit(
                          BoxFit.contain,
                          _imageSize!,
                          container,
                        );
                        final dest = fitted.destination;
                        final offset = Alignment.center
                            .inscribe(dest, Offset.zero & container)
                            .topLeft;
                        final imageRect = offset & dest;

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            LocalPhotoImage(
                              path: widget.imagePath,
                              fit: BoxFit.contain,
                            ),
                            if (boxed.isNotEmpty)
                              CustomPaint(
                                painter: _BoxPainter(
                                  pills: boxed,
                                  imageRect: imageRect,
                                  imageSize: _imageSize!,
                                  emphasized: widget.emphasizedPillIndices,
                                  labelBuilder: (index) =>
                                      l10n.pillNumber(index + 1),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({
    required this.pills,
    required this.imageRect,
    required this.imageSize,
    required this.emphasized,
    required this.labelBuilder,
  });

  final List<IdentifiedPill> pills;
  final Rect imageRect;
  final Size imageSize;
  final Set<int> emphasized;
  final String Function(int pillIndex) labelBuilder;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = imageRect.width / imageSize.width;
    final sy = imageRect.height / imageSize.height;

    for (final pill in pills) {
      final box = pill.box;
      if (box.length != 4) continue;
      final color = PillBoxColors.forPillIndex(pill.pillIndex);
      final highlight = emphasized.contains(pill.pillIndex);
      final rect = Rect.fromLTRB(
        imageRect.left + box[0] * sx,
        imageRect.top + box[1] * sy,
        imageRect.left + box[2] * sx,
        imageRect.top + box[3] * sy,
      );
      final stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = highlight ? 5 : 3;
      canvas.drawRect(rect, stroke);

      final fill = Paint()
        ..color = color.withValues(alpha: highlight ? 0.22 : 0.12);
      canvas.drawRect(rect, fill);

      final label = labelBuilder(pill.pillIndex);
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: Colors.white,
            fontSize: highlight ? 13 : 12,
            fontWeight: FontWeight.w700,
            backgroundColor: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, rect.topLeft + const Offset(4, 4));
    }
  }

  @override
  bool shouldRepaint(covariant _BoxPainter oldDelegate) {
    return oldDelegate.pills != pills ||
        oldDelegate.imageRect != imageRect ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.emphasized != emphasized;
  }
}
