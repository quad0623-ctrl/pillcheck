import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/theme/app_colors.dart';

/// Persistent medical disclaimer — not dismissible.
class DisclaimerBar extends StatelessWidget {
  const DisclaimerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.warningBg,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, size: 16, color: AppColors.warningInk),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.disclaimer,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.warningInk,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              l10n.copyrightNotice,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.warningInk.withValues(alpha: 0.85),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
