import 'package:flutter/material.dart';

/// Colours and type of the partner page `/ui` (its <style> block), kept together.
abstract final class FlowStyle {
  /// null = the phone's own UI font, as the page uses it. Screenshot tests set a bundled font.
  static String? fontFamily;

  // start page, spinner (dark)
  static const ink = Color(0xFF0A0A0A);
  static const tipText = Color(0xFFE5E7EB);
  static const sub = Color(0xFF9CA3AF);
  static const check = Color(0xFF10D3A0);
  static const tipLine = Color(0x14FFFFFF);
  static const outline = Color(0x737F7F7F);

  // result and error pages (light)
  static const page = Color(0xFFF7F8FA);
  static const text = Color(0xFF111111);
  static const gray = Color(0xFF6B7280);
  static const gray600 = Color(0xFF4B5563);
  static const gray700 = Color(0xFF374151);
  static const line = Color(0xFFE5E7EB);
  static const teal = Color(0xFF0F766E);
  static const tealPressed = Color(0xFF0D5C56);

  static TextStyle style({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = text,
    double? height,
    FontStyle? fontStyle,
    double? letterSpacing,
    List<String>? fallback,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      fontFamilyFallback: fallback,
    );
  }

  static TextStyle mono({double size = 14, Color color = text}) => TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: fontFamily == null ? null : [fontFamily!],
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color,
      );

  /// The flow screens use plain Material with the page's font, not the app theme's.
  static ThemeData theme(Brightness b) => ThemeData(
        useMaterial3: true,
        brightness: b,
        fontFamily: fontFamily,
        scaffoldBackgroundColor: b == Brightness.dark ? ink : page,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, brightness: b),
      );
}

/// .btn-primary / .btn-secondary of the page.
class FlowButton extends StatelessWidget {
  const FlowButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.marginTop = 20,
    this.maxWidth,
  })  : primary = true,
        color = FlowStyle.teal,
        border = null;

  const FlowButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = Colors.white,
    this.border = FlowStyle.outline,
    this.marginTop = 12,
    this.maxWidth,
  }) : primary = false;

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final Color color;
  final Color? border;
  final double marginTop;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(14);
    Widget button = Material(
      color: primary ? FlowStyle.teal : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: primary ? BorderSide.none : BorderSide(color: border ?? color),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        highlightColor: primary ? FlowStyle.tealPressed : null,
        splashColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.all(primary ? 16 : 15),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: FlowStyle.style(
              size: 16,
              weight: FontWeight.w600,
              color: primary ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
    if (!enabled) button = Opacity(opacity: 0.55, child: button);
    button = SizedBox(width: double.infinity, child: button);
    if (maxWidth != null) {
      button = ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth!), child: button);
    }
    return Padding(padding: EdgeInsets.only(top: marginTop), child: button);
  }
}
