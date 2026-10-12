import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/theme/app_colors.dart';

/// The four shooting lines from the live `/ui` page, with the same check marks.
class ServerCaptureTips extends StatelessWidget {
  const ServerCaptureTips({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tips = l10n.captureCoachLine
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.captureHint,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 15,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 10),
        for (final tip in tips) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check,
                  size: 18,
                  color: AppColors.accentBright,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tip,
                    style: const TextStyle(
                      color: AppColors.body,
                      fontSize: 15,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
        ],
      ],
    );
  }
}
