import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Light press scale + haptic, similar to major Korean fintech apps.
class TactileScale extends StatefulWidget {
  const TactileScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.onTap,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 90),
  });

  final Widget child;
  final bool enabled;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;

  @override
  State<TactileScale> createState() => _TactileScaleState();
}

class _TactileScaleState extends State<TactileScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    if (_pressed == value) return;
    setState(() => _pressed = value);
    if (value) {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed && widget.enabled ? widget.pressedScale : 1.0;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: scale,
          duration: widget.duration,
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
