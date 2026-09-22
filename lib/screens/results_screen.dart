import 'package:flutter/material.dart';
import 'package:pillcheck/config/api_config.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/state/scan_controller.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/widgets/confidence_bar.dart';
import 'package:pillcheck/widgets/mock_badge.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.scan});

  final ScanController scan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final response = scan.response;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resultsTitle),
        actions: [
          if (ApiConfig.useMock || (response?.demo ?? false))
            const Center(child: MockBadge()),
          const SizedBox(width: 8),
        ],
      ),
      body: response == null || response.detections.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noResultsYet,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                if (response.agreement != null)
                  _EnsembleSummary(response: response, l10n: l10n),
                if (response.catalogSize > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      l10n.catalogScope(response.catalogSize),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                Text(
                  l10n.pillsFound(response.detections.length),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(l10n.tapToConfirmHint, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),
                ...response.detections.asMap().entries.map((entry) {
                  return _DetectionBlock(
                    scan: scan,
                    detection: entry.value,
                    detectionIndex: entry.key,
                  );
                }),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: scan.selectedCandidate == null
                      ? null
                      : () async {
                          await scan.confirmSelection();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.confirmedSaved)),
                          );
                        },
                  child: Text(l10n.confirmSelection),
                ),
              ],
            ),
    );
  }
}

class _DetectionBlock extends StatelessWidget {
  const _DetectionBlock({
    required this.scan,
    required this.detection,
    required this.detectionIndex,
  });

  final ScanController scan;
  final PillDetection detection;
  final int detectionIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (detection.outsideCatalog || detection.candidates.isEmpty) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.outsideCatalog, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(l10n.outsideCatalogHint),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detectionIndex > 0) const SizedBox(height: 8),
        ...detection.candidates.map((c) {
          final selected = scan.selectedDetectionIndex == detectionIndex &&
              scan.selectedCandidateRank == c.rank;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: selected ? AppColors.accentSoft : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: selected ? AppColors.accent : AppColors.line,
                  width: selected ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => scan.selectCandidate(detectionIndex, c.rank),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${c.rank}. ${c.name}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text('${(c.score * 100).round()}%'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(c.kCode, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      ConfidenceBar(score: c.score),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _EnsembleSummary extends StatelessWidget {
  const _EnsembleSummary({required this.response, required this.l10n});

  final IdentifyResponse response;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final tier = response.agreementTier;
    final (bg, fg, label) = switch (tier) {
      AgreementTier.strong => (
          const Color(0xFFE8F2EF),
          const Color(0xFF1A5C4A),
          l10n.agreementStrong,
        ),
      AgreementTier.medium => (
          const Color(0xFFFFF4E0),
          const Color(0xFF7A5A00),
          l10n.agreementMedium,
        ),
      AgreementTier.weak => (
          AppColors.warningBg,
          AppColors.warningInk,
          l10n.agreementWeak,
        ),
    };

    final drug = response.primaryDrug;
    final imprint = response.imprintText;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
          if (imprint != null && imprint.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${l10n.imprintLabel}: $imprint',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ],
          if (drug != null &&
              drug.shape.isNotEmpty &&
              drug.color1.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.drugMeta(drug.shape, drug.color1),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ],
        ],
      ),
    );
  }
}
