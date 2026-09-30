import 'package:flutter/material.dart';

/// Colors sampled from the launcher icon: sky #50C0F8, mid #28B0F0, deep #005098.
/// Body text stays dark so contrast stays above WCAG AAA on the light surfaces.
abstract final class AppColors {
  static const background = Color(0xFFF3F8FC);
  static const surface = Color(0xFFFBFCFE);
  static const ink = Color(0xFF102033);
  static const muted = Color(0xFF3A5670);
  static const line = Color(0xFFD5E4F2);
  static const accent = Color(0xFF005098);
  static const accentBright = Color(0xFF28B0F0);
  static const accentSoft = Color(0xFFE7F5FD);
  static const warningBg = Color(0xFFF8EBE7);
  static const warningInk = Color(0xFF8A2A1B);
}
