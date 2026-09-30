import 'dart:ui' show Offset, Rect, Size;

/// Shared framing guide geometry for capture preview and in-app camera.
///
/// The server receives the full photo (no crop to this rect). The frame is a
/// UX target: pills should fill roughly half of this area or more.
abstract final class CaptureFrameMetrics {
  static const widthFactor = 0.72;
  static const heightFactor = 0.58;
  static const borderRadius = 16.0;
  static const borderWidth = 2.5;

  static Rect frameRectWithin(Size viewport) {
    final frameW = viewport.width * widthFactor;
    final frameH = viewport.height * heightFactor;
    return Rect.fromCenter(
      center: Offset(viewport.width / 2, viewport.height / 2),
      width: frameW,
      height: frameH,
    );
  }

  /// Fits [aspectRatio] inside [maxSize] like [BoxFit.contain].
  static Size containSize(double aspectRatio, Size maxSize) {
    if (aspectRatio <= 0) return maxSize;
    var w = maxSize.width;
    var h = w / aspectRatio;
    if (h > maxSize.height) {
      h = maxSize.height;
      w = h * aspectRatio;
    }
    return Size(w, h);
  }
}
