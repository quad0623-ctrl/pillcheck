import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/theme/app_colors.dart';

/// Cycles through analyze steps while [active] is true.
class AnalyzeProgressBanner extends StatefulWidget {
  const AnalyzeProgressBanner({super.key, required this.active});

  final bool active;

  @override
  State<AnalyzeProgressBanner> createState() => _AnalyzeProgressBannerState();
}

class _AnalyzeProgressBannerState extends State<AnalyzeProgressBanner> {
  int _step = 0;
  Timer? _timer;

  @override
  void didUpdateWidget(covariant AnalyzeProgressBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _step = 0;
      _startTimer();
    } else if (!widget.active && oldWidget.active) {
      _timer?.cancel();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.active) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() => _step = (_step + 1) % 3);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      l10n.analyzeStepFindPills,
      l10n.analyzeStepReadImprint,
      l10n.analyzeStepMatchName,
    ];
    final label = steps[_step.clamp(0, 2)];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.accent,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(3, (i) {
              final filled = i <= _step;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 4,
                    decoration: BoxDecoration(
                      color: filled
                          ? AppColors.accent
                          : AppColors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
