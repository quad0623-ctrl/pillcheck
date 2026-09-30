import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/config/api_config.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/dur_models.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/state/scan_controller.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/utils/drug_appearance.dart';
import 'package:pillcheck/utils/pill_copy.dart';
import 'package:pillcheck/widgets/dur_panels.dart';
import 'package:pillcheck/widgets/app_buttons.dart';
import 'package:pillcheck/widgets/official_drug_photo.dart';
import 'package:pillcheck/widgets/pill_compare_row.dart';
import 'package:pillcheck/widgets/pill_photo_with_boxes.dart';
import 'package:pillcheck/services/ui_prefs.dart';
import 'package:pillcheck/ui/pill_box_colors.dart';
import 'package:pillcheck/screens/in_app_camera_screen.dart';
import 'package:pillcheck/widgets/mock_badge.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.scan,
    this.onOpenSettings,
    this.onViewHistory,
  });

  final ScanController scan;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onViewHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final response = scan.response;

    if (response == null || response.pills.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.resultsTitle),
          actions: [
            if (onOpenSettings != null)
              IconButton(
                onPressed: onOpenSettings,
                tooltip: l10n.settingsTitle,
                icon: const Icon(Icons.settings_outlined),
              ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.noResultsYet,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: scan,
      builder: (context, _) {
        final resp = scan.response!;
        final emphasized = _emphasizedPillIndices(resp.pills);
        return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resultsTitle),
        actions: [
          if (ApiConfig.useMock || resp.demo)
            const Center(child: MockBadge()),
          if (onOpenSettings != null)
            IconButton(
              onPressed: onOpenSettings,
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
            ),
        ],
      ),
      body: Column(
              children: [
                Expanded(
                  child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              children: [
                Text(
                  l10n.catalogScope(resp.catalogSize),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.pillsFound(resp.nPills > 0
                      ? resp.nPills
                      : resp.pills.length),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(l10n.tapToConfirmHint, style: theme.textTheme.bodyMedium),
                if (scan.photo != null &&
                    resp.pills.any((p) => p.box.length == 4)) ...[
                  const SizedBox(height: 16),
                  PillPhotoWithBoxes(
                    imagePath: scan.photo!.path,
                    pills: resp.pills,
                    emphasizedPillIndices: emphasized,
                    serverImageWidth: resp.imageWidth,
                    serverImageHeight: resp.imageHeight,
                  ),
                ],
                if (scan.durLoading) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.durLoadingHint,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                if (scan.durError != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _networkErrorText(l10n, scan.durError!),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: scan.refreshDur,
                        child: Text(l10n.retryAction),
                      ),
                    ],
                  ),
                ],
                if (scan.durResponse != null) ...[
                  const SizedBox(height: 16),
                  DurSummaryBanners(dur: scan.durResponse!),
                ],
                const SizedBox(height: 8),
                ...resp.pills.map(
                  (pill) => _PillCard(scan: scan, pill: pill),
                ),
              ],
            ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: AppFilledButton(
                    onPressed: scan.canSaveToHistory
                        ? () async {
                            final confirmed = await _confirmSave(context);
                            if (!confirmed || !context.mounted) return;
                            final saved = await scan.saveResolvedToHistory();
                            if (!context.mounted) return;
                            final firstCoach =
                                await UiPrefs.consumeFirstSaveCoachmark();
                            if (!context.mounted) return;
                            if (firstCoach && saved > 0) {
                              await _showFirstSaveCoach(context);
                            }
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.referencesSaved(saved)),
                                action: onViewHistory == null
                                    ? null
                                    : SnackBarAction(
                                        label: l10n.viewHistory,
                                        onPressed: onViewHistory!,
                                      ),
                              ),
                            );
                          }
                        : null,
                    child: Text(l10n.confirmSelection),
                  ),
                ),
              ],
            ),
    );
      },
    );
  }

  Set<int> _emphasizedPillIndices(List<IdentifiedPill> pills) {
    final indices = <int>{};
    for (final pill in pills) {
      if (scan.selectedChoiceByPillIndex.containsKey(pill.pillIndex)) {
        indices.add(pill.pillIndex);
      } else if (pill.status == PillStatus.confirmed && !pill.showChoices) {
        indices.add(pill.pillIndex);
      }
    }
    return indices;
  }

  Future<void> _showFirstSaveCoach(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.firstSaveCoachTitle),
        content: Text(l10n.firstSaveCoachBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.galleryFrameHintDismiss),
          ),
          if (onViewHistory != null)
            AppFilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                onViewHistory!();
              },
              child: Text(l10n.viewHistory),
            ),
        ],
      ),
    );
  }

  Future<bool> _confirmSave(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.saveReferenceTitle),
            content: Text(
              l10n.saveReferenceSummary(
                scan.resolvedPillCount,
                scan.skippedPillCount,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancelAction),
              ),
              AppFilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.saveReferenceAction),
              ),
            ],
          ),
        ) ??
        false;
  }
}

TextStyle? _readableMeta(ThemeData theme) {
  return theme.textTheme.bodySmall?.copyWith(
    fontSize: 14,
    color: AppColors.ink,
    height: 1.4,
  );
}

String _networkErrorText(AppLocalizations l10n, String code) {
  return switch (code) {
    'timeout' => l10n.errorTimeout,
    'network' => l10n.errorNetwork,
    _ => l10n.errorServer,
  };
}

class _PillCard extends StatelessWidget {
  const _PillCard({required this.scan, required this.pill});

  final ScanController scan;
  final IdentifiedPill pill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final durItem = _durItemForPill();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l10n.pillNumber(pill.pillIndex + 1),
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                _StatusChip(status: pill.status, l10n: l10n),
              ],
            ),
            if (pill.status == PillStatus.confirmed && pill.showDrugName) ...[
              const SizedBox(height: 10),
              Text(
                localizedDrugName(l10n, pill.drug!),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(pill.drug!.code, style: _readableMeta(theme)),
            ] else if (pill.status == PillStatus.unsure &&
                pill.showDrugName &&
                !pill.showChoices) ...[
              const SizedBox(height: 10),
              Text(
                localizedDrugName(l10n, pill.drug!),
                style: theme.textTheme.titleLarge,
              ),
              Text(pill.drug!.code, style: _readableMeta(theme)),
            ],
            if (_officialPhotoCode() != null &&
                scan.photo != null &&
                pill.box.length == 4) ...[
              const SizedBox(height: 12),
              PillCompareRow(
                imagePath: scan.photo!.path,
                box: pill.box,
                code: _officialPhotoCode()!,
                imageUrl: _officialImageUrl(_officialPhotoCode()!),
                serverImageWidth: scan.response?.imageWidth ?? 0,
                serverImageHeight: scan.response?.imageHeight ?? 0,
              ),
            ] else if (_officialPhotoCode() != null) ...[
              const SizedBox(height: 12),
              OfficialDrugPhoto(
                code: _officialPhotoCode()!,
                imageUrl: _officialImageUrl(_officialPhotoCode()!),
              ),
            ],
            if (pill.isNationalList) ...[
              const SizedBox(height: 10),
              Text(
                l10n.nationalListTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF7A5A00),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(l10n.nationalListBody, style: theme.textTheme.bodyMedium),
            ],
            if (pill.isNationalPairExact) ...[
              const SizedBox(height: 6),
              Text(
                l10n.nationalPairExactHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF1A5C4A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (pill.appearanceClipped) ...[
              const SizedBox(height: 8),
              Text(
                l10n.appearanceClippedHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.warningInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (pill.appearanceUnreliable) ...[
              const SizedBox(height: 6),
              Text(
                l10n.appearanceUnreliableHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warningInk,
                ),
              ),
            ],
            if (localizedFaceKindHint(l10n, pill) != null) ...[
              const SizedBox(height: 6),
              Text(
                localizedFaceKindHint(l10n, pill)!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (localizedQualityHints(l10n, pill).isNotEmpty) ...[
              const SizedBox(height: 8),
              ...localizedQualityHints(l10n, pill).map(
                (h) => Text('• $h', style: theme.textTheme.bodySmall),
              ),
            ],
            if (pill.status == PillStatus.unknown) ...[
              const SizedBox(height: 10),
              Text(
                localizedPillMessage(l10n, pill),
                style: theme.textTheme.bodyMedium,
              ),
            ] else ...[
              if (pill.status == PillStatus.confirmed && pill.showDrugName) ...[
                if (pill.drug!.shape.isNotEmpty || pill.drug!.color1.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      localizedDrugMeta(
                        l10n,
                        pill.drug!.shape,
                        pill.drug!.color1,
                        color2: pill.drug!.color2,
                      ),
                      style: _readableMeta(theme),
                    ),
                  ),
              ],
              if (pill.imprintText.isNotEmpty &&
                  (pill.status == PillStatus.confirmed || pill.showChoices)) ...[
                const SizedBox(height: 6),
                Text(
                  '${l10n.imprintLabel}: ${pill.imprintText}',
                  style: _readableMeta(theme),
                ),
              ],
              if (pill.imprintConflict) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.imprintConflictWarning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.warningInk,
                  ),
                ),
              ],
              if (pill.status == PillStatus.unsure) ...[
                const SizedBox(height: 8),
                Text(
                  localizedPillMessage(l10n, pill),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ],
            if (pill.showChoices) ...[
              const SizedBox(height: 12),
              Text(
                pill.selectableCodes.length == 1
                    ? l10n.choicesPromptSingle
                    : l10n.choicesPrompt,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...pill.selectableCodes.map((code) {
                final candidate = pill.candidateForCode(code);
                final name = candidate != null
                    ? localizedCandidateName(l10n, candidate)
                    : (pill.drug != null && pill.drug!.code == code
                        ? localizedDrugName(l10n, pill.drug!)
                        : code);
                final selected =
                    scan.selectedChoiceByPillIndex[pill.pillIndex] == code;
                final accent = PillBoxColors.forPillIndex(pill.pillIndex);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: selected
                        ? accent.withValues(alpha: 0.12)
                        : AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: selected ? accent : AppColors.line,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => scan.selectChoice(pill.pillIndex, code),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: theme.textTheme.titleMedium),
                            Text(code, style: _readableMeta(theme)),
                            if (_candidateDetail(l10n, candidate) != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                _candidateDetail(l10n, candidate)!,
                                style: _readableMeta(theme),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
            if (pill.showOtherSideAction) ...[
              const SizedBox(height: 4),
              if (scan.sidesLoadingPillIndices.contains(pill.pillIndex))
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: pill.boxFormValue == null
                      ? null
                      : () => _pickOtherSide(context),
                  icon: const Icon(Icons.flip_camera_android_outlined),
                  label: Text(l10n.scanOtherSide),
                ),
              if (scan.sidesErrorByPillIndex[pill.pillIndex] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _sidesErrorText(
                      l10n,
                      scan.sidesErrorByPillIndex[pill.pillIndex]!,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
            ],
            if (durItem != null) ...[
              const Divider(height: 24),
              Text(l10n.durSectionTitle, style: theme.textTheme.titleSmall),
              DurItemPanel(item: durItem),
            ],
          ],
        ),
      ),
    );
  }

  DurItem? _durItemForPill() {
    final dur = scan.durResponse;
    if (dur == null) return null;
    final code = scan.resolvedCodeForPill(pill);
    if (code == null) return null;
    final direct = dur.items[code];
    if (direct != null) return direct;
    for (final item in dur.items.values) {
      if (item.code == code) return item;
    }
    return null;
  }

  Future<void> _pickOtherSide(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.otherSideTitle,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.otherSideHint,
                  style: Theme.of(sheetContext).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                AppFilledButton(
                  onPressed: () =>
                      Navigator.pop(sheetContext, ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  child: Text(l10n.takeOtherSidePhoto),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pop(sheetContext, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.pickFromGallery),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (source == null || !context.mounted) return;
    final XFile? backPhoto;
    if (source == ImageSource.camera) {
      final path = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const InAppCameraScreen()),
      );
      if (path == null || !context.mounted) return;
      backPhoto = XFile(path);
    } else {
      backPhoto = await ImagePicker().pickImage(
        source: source,
        maxWidth: 3072,
        maxHeight: 3072,
        imageQuality: 92,
      );
    }
    if (backPhoto == null || !context.mounted) return;
    final updated = await scan.analyzeOtherSide(
      pillIndex: pill.pillIndex,
      backPhoto: backPhoto,
    );
    if (!updated || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.sidesUpdated)),
    );
  }

  String? _officialPhotoCode() {
    final selected = scan.selectedChoiceByPillIndex[pill.pillIndex];
    if (selected != null && selected.isNotEmpty) return selected;
    if (pill.showDrugName) return pill.drug!.code;
    if (pill.isNationalList && (pill.drug?.code.isNotEmpty ?? false)) {
      return pill.drug!.code;
    }
    return null;
  }

  String? _officialImageUrl(String code) {
    final drug = pill.drug;
    if (drug != null && drug.code == code && drug.imageUrl.isNotEmpty) {
      return drug.imageUrl;
    }
    return null;
  }

  String? _candidateDetail(AppLocalizations l10n, PillCandidate? candidate) {
    if (candidate == null) return null;
    final parts = <String>[];
    if (candidate.shape.isNotEmpty || candidate.color1.isNotEmpty) {
      parts.add(
        localizedDrugMeta(l10n, candidate.shape, candidate.color1),
      );
    }
    final imprintParts = <String>[
      if (candidate.front.isNotEmpty) candidate.front,
      if (candidate.back.isNotEmpty) candidate.back,
    ];
    if (imprintParts.isNotEmpty) {
      parts.add('${l10n.imprintLabel}: ${imprintParts.join(' / ')}');
    }
    if (candidate.sizeMm.isNotEmpty) {
      final size = candidate.sizeMm.toLowerCase().contains('mm')
          ? candidate.sizeMm
          : '${candidate.sizeMm} mm';
      parts.add(size);
    }
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  String _sidesErrorText(AppLocalizations l10n, String code) {
    return switch (code) {
      'missing_box' => l10n.errorMissingPillBox,
      'timeout' => l10n.errorTimeout,
      'network' => l10n.errorNetwork,
      _ => l10n.errorOtherSide,
    };
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.l10n});

  final PillStatus status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      PillStatus.confirmed => (
          l10n.statusConfirmed,
          const Color(0xFFE8F2EF),
          const Color(0xFF1A5C4A),
        ),
      PillStatus.unsure => (
          l10n.statusUnsure,
          const Color(0xFFFFF4E0),
          const Color(0xFF7A5A00),
        ),
      PillStatus.unknown => (
          l10n.statusUnknown,
          AppColors.warningBg,
          AppColors.warningInk,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
