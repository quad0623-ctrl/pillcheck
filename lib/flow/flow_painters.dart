import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pillcheck/flow/flow_controller.dart';
import 'package:pillcheck/flow/flow_data.dart';
import 'package:pillcheck/flow/flow_style.dart';

/// Box and border colours of `/ui` (COLORS), and the darker card numbers (NUM_COLORS).
const flowStatusColors = {
  'confirmed': Color(0xFF059669),
  'unsure': Color(0xFFD97706),
  'unknown': Color(0xFFDC2626),
};
const flowNumColors = {
  'confirmed': Color(0xFF047857),
  'unsure': Color(0xFFB45309),
  'unknown': Color(0xFFDC2626),
};
const flowGray = Color(0xFF6B7280);

/// drawDetections of `/ui`: the photo with every box, drawn at the photo's own scale.
class DetectionsPainter extends CustomPainter {
  DetectionsPainter({
    required this.photo,
    required this.result,
    required this.backLabel,
  });

  final FlowPhoto photo;
  final FlowResult result;
  final String backLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final w = photo.width.toDouble(), h = photo.height.toDouble();
    canvas.save();
    canvas.scale(size.width / w, size.height / h);
    canvas.drawImage(photo.image, Offset.zero, Paint()..filterQuality = FilterQuality.medium);

    final data = result.data;
    final img = asMap(data['image']);
    final iw = isNum(img['width']) ? (img['width'] as num).toDouble() : w;
    final ih = isNum(img['height']) ? (img['height'] as num).toDouble() : h;
    final sx = w / iw, sy = h / ih;
    final lw = math.max(3.0, (math.max(w, h) / 300).roundToDouble());
    final font = math.max(16.0, (math.max(w, h) / 45).roundToDouble());

    // weak peaks: below the detector threshold, not classified (and the pills past the server's
    // per-photo limit: found, not identified)
    final det = asMap(data['detector']);
    final cut = det['max_reached'] == true ? maps(det['skipped_boxes']) : const <Map<String, dynamic>>[];
    for (final wb in [...maps(data['weak_boxes']), ...cut]) {
      final b = boxOf(wb['box']);
      if (b == null) continue;
      final r = Rect.fromLTRB(b[0] * sx, b[1] * sy, b[2] * sx, b[3] * sy);
      _dashedRect(
        canvas,
        r,
        Paint()
          ..color = const Color(0xD9FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, lw - 1),
        lw * 3,
        lw * 2,
      );
      final s = fixed(wb['score'], 2);
      final tp = _text(s, font * 0.7, FontWeight.w400);
      canvas.drawRect(
        Rect.fromLTWH(r.left, r.bottom, tp.width + 8, font * 0.85),
        Paint()..color = const Color(0x99000000),
      );
      tp.paint(canvas, Offset(r.left + 4, r.bottom + (font * 0.85 - tp.height) / 2));
    }

    for (var i = 0; i < result.pills.length; i++) {
      final p = result.pills[i];
      final b = boxOf(p['box']);
      if (b == null) continue;
      final col = flowStatusColors[p['status']] ?? flowGray;
      final r = Rect.fromLTRB(b[0] * sx, b[1] * sy, b[2] * sx, b[3] * sy);
      final stroke = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = lw;
      if (p['box_quality'] == 'low') {
        _dashedRect(canvas, r, stroke, lw * 4, lw * 2);
      } else {
        canvas.drawRect(r, stroke);
      }
      final label = result.sides ? backLabel : '${i + 1}  ${fixed(p['box_score'], 2)}';
      final tp = _text(label, font, FontWeight.w700);
      final ty = math.max(0.0, r.top - font * 1.3);
      canvas.drawRect(Rect.fromLTWH(r.left, ty, tp.width + 12, font * 1.3), Paint()..color = col);
      tp.paint(canvas, Offset(r.left + 6, ty + (font * 1.3 - tp.height) / 2));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DetectionsPainter old) =>
      old.photo != photo || old.result != result || old.backLabel != backLabel;
}

/// pillCrop of `/ui`: the square the server cuts (box side x 1.30) on white.
class PillCropPainter extends CustomPainter {
  PillCropPainter({required this.photo, required this.data, required this.box});

  final FlowPhoto photo;
  final Map<String, dynamic> data;
  final List<double> box;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final img = asMap(data['image']);
    final w = photo.width.toDouble(), h = photo.height.toDouble();
    final sx = isNum(img['width']) ? w / (img['width'] as num) : 1.0;
    final sy = isNum(img['height']) ? h / (img['height'] as num) : 1.0;
    final side = math.max(box[2] - box[0], box[3] - box[1]) * 1.30;
    final cx = (box[0] + box[2]) / 2, cy = (box[1] + box[3]) / 2;
    final src = Rect.fromLTWH((cx - side / 2) * sx, (cy - side / 2) * sy, side * sx, side * sy);
    canvas.drawImageRect(photo.image, src, Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  bool shouldRepaint(covariant PillCropPainter old) =>
      old.photo != photo || old.box != box;
}

/// drawSides of `/ui`: side 1 and side 2 crops next to each other on #111, with their labels.
class SidesPainter extends CustomPainter {
  SidesPainter({
    required this.front,
    required this.back,
    required this.backBox,
    required this.label1,
    required this.label2,
    this.fitInSquare = false,
  });

  final FlowFront front;
  final FlowPhoto back;
  final List<double> backBox;
  final String label1;
  final String label2;

  /// The "your photo" tile: the same picture, contained in a white square.
  final bool fitInSquare;

  static const s = 360.0, pad = 12.0;
  static const width = s * 2 + pad * 3;
  static const height = s + pad * 2 + 34;

  @override
  void paint(Canvas canvas, Size size) {
    if (fitInSquare) {
      canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    }
    final k = math.min(size.width / width, size.height / height);
    canvas.save();
    canvas.translate((size.width - width * k) / 2, (size.height - height * k) / 2);
    canvas.scale(k);
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), Paint()..color = const Color(0xFF111111));
    final faces = [
      (front.photo, front.box, label1),
      (back, backBox, label2),
    ];
    for (var j = 0; j < faces.length; j++) {
      final (photo, b, label) = faces[j];
      final cw = photo.width.toDouble(), ch = photo.height.toDouble();
      final side = math.min(math.max(b[2] - b[0], b[3] - b[1]) * 1.3, math.min(cw, ch));
      final sx = math.min(math.max((b[0] + b[2]) / 2 - side / 2, 0.0), cw - side);
      final sy = math.min(math.max((b[1] + b[3]) / 2 - side / 2, 0.0), ch - side);
      final ox = pad + j * (s + pad);
      canvas.drawImageRect(
        photo.image,
        Rect.fromLTWH(sx, sy, side, side),
        Rect.fromLTWH(ox, pad, s, s),
        Paint()..filterQuality = FilterQuality.medium,
      );
      final tp = _text(label, 22, FontWeight.w700);
      tp.paint(canvas, Offset(ox + 4, s + pad + 26 - tp.height * 0.8));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SidesPainter old) =>
      old.front != front || old.back != back || old.backBox != backBox;
}

TextPainter _text(String s, double size, FontWeight weight) {
  return TextPainter(
    text: TextSpan(
      text: s,
      style: FlowStyle.style(size: size, weight: weight, color: Colors.white, height: 1.0),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
}

void _dashedRect(Canvas canvas, Rect r, Paint paint, double dash, double gap) {
  void line(Offset a, Offset b) {
    final len = (b - a).distance;
    if (len == 0) return;
    final dir = (b - a) / len;
    var d = 0.0;
    while (d < len) {
      final e = math.min(d + dash, len);
      canvas.drawLine(a + dir * d, a + dir * e, paint);
      d = e + gap;
    }
  }

  line(r.topLeft, r.topRight);
  line(r.topRight, r.bottomRight);
  line(r.bottomRight, r.bottomLeft);
  line(r.bottomLeft, r.topLeft);
}
