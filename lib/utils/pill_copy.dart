import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/utils/ui_language.dart';

String localizedDrugName(
  AppLocalizations l10n,
  DrugSummary drug,
) =>
    drug.displayNameFor(drugNameLanguageCodeFromL10n(l10n.localeName));

String localizedCandidateName(
  AppLocalizations l10n,
  PillCandidate candidate,
) =>
    candidate.displayNameFor(drugNameLanguageCodeFromL10n(l10n.localeName));

String _outsideCatalogMessage(AppLocalizations l10n, IdentifiedPill pill) {
  final text = pill.messageParamText.isNotEmpty
      ? pill.messageParamText
      : pill.imprintText;
  if (text.isEmpty) return l10n.statusUnknownHint;
  return l10n.msgOutsideCatalog(text);
}

String localizedPillMessage(AppLocalizations l10n, IdentifiedPill pill) {
  if (pill.isNationalTwin) return l10n.nationalTwinBody;
  switch (pill.messageKey) {
    case 'confirmed':
      return l10n.msgConfirmed;
    case 'tied':
      return l10n.msgTied;
    case 'not_recognized':
      return l10n.msgNotRecognized;
    case 'outside_catalog':
      return _outsideCatalogMessage(l10n, pill);
    case 'sides_differ':
      return l10n.msgSidesDiffer;
    case 'unsure':
      if (!pill.showChoices) return l10n.msgUnsureRetake;
      return l10n.msgTied;
    default:
      if (pill.status == PillStatus.unknown) return l10n.statusUnknownHint;
      if (pill.status == PillStatus.unsure) {
        if (!pill.showChoices) return l10n.msgUnsureRetake;
        return l10n.msgTied;
      }
      return l10n.msgConfirmed;
  }
}

String? localizedFaceKindHint(AppLocalizations l10n, IdentifiedPill pill) {
  switch (pill.faceKind.toUpperCase()) {
    case 'LOGO':
      return l10n.faceKindLogo;
    case 'SCORE_ONLY':
      return l10n.faceKindScoreOnly;
    case 'BLANK':
      return l10n.faceKindBlank;
    default:
      return null;
  }
}

List<String> localizedQualityHints(AppLocalizations l10n, IdentifiedPill pill) {
  if (pill.qualityHintCodes.isEmpty) return const [];
  return pill.qualityHintCodes.map((code) {
    switch (code) {
      case 'small':
        return l10n.hintSmall;
      case 'blur':
      case 'blurry':
        return l10n.hintBlur;
      default:
        return '';
    }
  }).where((s) => s.isNotEmpty).toList();
}
