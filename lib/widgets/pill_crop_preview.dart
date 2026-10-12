import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/widgets/local_photo_image.dart';

/// Zooms to one server `box` on the user's photo for side-by-side compare.
class PillCropPreview extends StatefulWidget {
  const PillCropPreview({
    super.key,
    required this.imagePath,
    required this.box,
    this.serverImageWidth = 0,
    this.serverImageHeight = 0,
    this.height = 120,
  });

  final String imagePath;
  final List<int> box;
  final int serverImageWidth;
  final int serverImageHeight;
  final double height;

  @override
  State<PillCropPreview> createState() => _PillCropPreviewState();
}

class _PillCropPreviewState extends State<PillCropPreview> {
  Size? _imageSize;

  @override
  void initState() {
    super.initState();
    _loadSize();
  }

  @override
  void didUpdateWidget(covariant PillCropPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) _loadSize();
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
    setState(() => _imageSize = Size(w, h));
    frame.image.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final box = widget.box;
    if (box.length != 4 || _imageSize == null) {
      return SizedBox(
        height: widget.height,
        child: ColoredBox(
          color: AppColors.accentSoft,
          child: Center(
            child: _imageSize == null
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    l10n.yourPhotoLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
          ),
        ),
      );
    }

    final iw = _imageSize!.width;
    final ih = _imageSize!.height;
    final x1 = box[0].toDouble();
    final y1 = box[1].toDouble();
    final x2 = box[2].toDouble();
    final y2 = box[3].toDouble();
    final cropW = (x2 - x1).clamp(1, iw);
    final cropH = (y2 - y1).clamp(1, ih);
    final cx = (x1 + x2) / 2;
    final cy = (y1 + y2) / 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.yourPhotoLabel,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 13,
                color: AppColors.muted,
              ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: AppColors.accentSoft,
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: ClipRect(
                child: Align(
                  alignment: Alignment(
                    -1 + 2 * (cx / iw),
                    -1 + 2 * (cy / ih),
                  ),
                  widthFactor: cropW / iw,
                  heightFactor: cropH / ih,
                  child: LocalPhotoImage(
                    path: widget.imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
