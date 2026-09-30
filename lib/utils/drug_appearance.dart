import 'package:pillcheck/l10n/app_localizations.dart';

/// Maps MFDS catalog shape/color strings (usually Korean) to UI language.
String localizedDrugShape(AppLocalizations l10n, String raw) {
  final value = raw.trim();
  if (value.isEmpty) return value;
  return switch (value) {
    '원형' => l10n.shapeRound,
    '타원형' => l10n.shapeOval,
    '장방형' => l10n.shapeCapsule,
    '삼각형' => l10n.shapeTriangle,
    '사각형' => l10n.shapeSquare,
    '오각형' => l10n.shapePentagon,
    '육각형' => l10n.shapeHexagon,
    '팔각형' => l10n.shapeOctagon,
    '마름모형' => l10n.shapeDiamond,
    _ => value,
  };
}

String localizedDrugColor(AppLocalizations l10n, String raw) {
  final value = raw.trim();
  if (value.isEmpty) return value;
  return switch (value) {
    '하양' || '흰색' || '백색' => l10n.colorWhite,
    '분홍' || '분홍색' => l10n.colorPink,
    '노랑' || '노란색' || '황색' => l10n.colorYellow,
    '주황' || '주황색' => l10n.colorOrange,
    '연두' || '연두색' => l10n.colorLightGreen,
    '초록' || '녹색' => l10n.colorGreen,
    '파랑' || '청색' => l10n.colorBlue,
    '보라' || '자색' => l10n.colorPurple,
    '갈색' => l10n.colorBrown,
    '회색' => l10n.colorGray,
    '검정' || '검은색' => l10n.colorBlack,
    '빨강' || '적색' => l10n.colorRed,
    _ => value,
  };
}

String localizedDrugMeta(
  AppLocalizations l10n,
  String shape,
  String color1, {
  String color2 = '',
}) {
  final shapeLabel =
      shape.isNotEmpty ? localizedDrugShape(l10n, shape) : '';
  final colors = <String>[];
  if (color1.isNotEmpty) colors.add(localizedDrugColor(l10n, color1));
  if (color2.isNotEmpty && color2 != color1) {
    colors.add(localizedDrugColor(l10n, color2));
  }
  final colorLabel = colors.join(' · ');
  if (shapeLabel.isEmpty) return colorLabel;
  if (colorLabel.isEmpty) return shapeLabel;
  return l10n.drugMeta(shapeLabel, colorLabel);
}
