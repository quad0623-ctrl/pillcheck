import 'package:pillcheck/l10n/app_localizations.dart';

/// Maps MFDS DUR `warnings[].type` to reviewed plain-language strings (§8.4).
String durPlainWarning(
  AppLocalizations l10n,
  String type, {
  String? ingredient,
  String? group,
}) {
  final ingr = (ingredient != null && ingredient.isNotEmpty)
      ? ingredient
      : l10n.durIngredientFallback;
  final grp =
      (group != null && group.isNotEmpty) ? group : l10n.durGroupFallback;

  switch (type) {
    case '병용금기':
      return l10n.durPlainContraindicationMix;
    case '임부금기':
      return l10n.durPlainPregnancy;
    case '특정연령대금기':
      return l10n.durPlainAge;
    case '용량주의':
      return l10n.durPlainDoseLimit(ingr);
    case '투여기간주의':
      return l10n.durPlainDuration;
    case '노인주의':
      return l10n.durPlainElderly;
    case '효능군중복':
      return l10n.durPlainDuplicateEffect(grp);
    case '분할주의':
    case '서방정분할주의':
      return l10n.durPlainDoNotSplit;
    case '첨가제주의':
      return l10n.durPlainAdditive;
    default:
      return type.isNotEmpty ? type : l10n.durPlainGeneric;
  }
}

/// Short DUR category title for the UI language (API sends Korean `type`).
String durWarningTypeTitle(AppLocalizations l10n, String type) {
  switch (type) {
    case '병용금기':
      return l10n.durTypeContraindication;
    case '임부금기':
      return l10n.durTypePregnancy;
    case '특정연령대금기':
      return l10n.durTypeAge;
    case '용량주의':
      return l10n.durTypeDose;
    case '투여기간주의':
      return l10n.durTypeDuration;
    case '노인주의':
      return l10n.durTypeElderly;
    case '효능군중복':
      return l10n.durTypeDuplicate;
    case '분할주의':
    case '서방정분할주의':
      return l10n.durTypeDoNotSplit;
    case '첨가제주의':
      return l10n.durTypeAdditive;
    default:
      return type.isNotEmpty ? type : l10n.durTypeGeneric;
  }
}
