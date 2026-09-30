import 'package:flutter/widgets.dart';

/// Korean UI shows Korean drug names; every other UI language uses English.
bool useKoreanDrugNames(Locale locale) => locale.languageCode == 'ko';

String drugNameLanguageCode(Locale locale) =>
    useKoreanDrugNames(locale) ? 'ko' : 'en';

String drugNameLanguageCodeFromL10n(String localeName) {
  final code = localeName.split('_').first;
  return code == 'ko' ? 'ko' : 'en';
}
