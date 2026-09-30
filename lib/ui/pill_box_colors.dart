import 'package:flutter/material.dart';

abstract final class PillBoxColors {
  static const palette = [
    Color(0xFF1A5C4A),
    Color(0xFF005098),
    Color(0xFFC45A11),
    Color(0xFF6B4FA0),
    Color(0xFF8A2A1B),
    Color(0xFF2E6B3E),
    Color(0xFF0E7490),
    Color(0xFF9A3412),
  ];

  static Color forPillIndex(int index) => palette[index % palette.length];
}
