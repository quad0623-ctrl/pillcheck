import 'package:flutter/material.dart';
import 'package:pillcheck/widgets/tactile_scale.dart';

class AppFilledButton extends StatelessWidget {
  const AppFilledButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.style,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? FilledButton(
            onPressed: null,
            style: style,
            child: child,
          )
        : FilledButton.icon(
            onPressed: null,
            style: style,
            icon: icon!,
            label: child,
          );

    return TactileScale(
      enabled: onPressed != null,
      onTap: onPressed,
      child: button,
    );
  }
}

class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.style,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? OutlinedButton(
            onPressed: null,
            style: style,
            child: child,
          )
        : OutlinedButton.icon(
            onPressed: null,
            style: style,
            icon: icon!,
            label: child,
          );

    return TactileScale(
      enabled: onPressed != null,
      onTap: onPressed,
      child: button,
    );
  }
}
