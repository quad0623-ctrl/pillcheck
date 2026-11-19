// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => 'Capture';

  @override
  String get captureHint => 'Take a photo of one or more pills.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get disclaimer =>
      'For reference only. Confirm with a pharmacist or doctor before taking anything.';

  @override
  String get resultsTitle => 'Results';

  @override
  String get resultsMock => 'Mock mode — API not connected yet.';

  @override
  String get mockBadge => 'Demo';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No scans yet.';

  @override
  String get onboardingWelcomeTitle => 'How PillCheck works';

  @override
  String get onboardingWelcomeBody =>
      'Photo AI references 4,519 drugs. If several look alike, we show up to 8 candidates. Results are for reference only—not a final diagnosis. You choose when needed.';

  @override
  String get onboardingCaptureTitle => 'Tips for a clear photo';

  @override
  String get onboardingCaptureTip1 =>
      'Use a dark, plain surface (black paper or cloth).';

  @override
  String get onboardingCaptureTip2 =>
      'Hold the phone straight above the pills.';

  @override
  String get onboardingCaptureTip3 =>
      'Move close enough that each pill is clearly visible.';

  @override
  String get onboardingCaptureTip4 => 'Use bright, even light when you shoot.';

  @override
  String get onboardingCaptureTip5 => 'Take a photo of one or more pills.';

  @override
  String get captureCoachLine =>
      'Shoot on a dark, plain surface (black paper or cloth).\nHold the phone straight above the pills.\nMove close enough that each pill is clearly visible.\nUse bright, even light when you shoot.\nAvoid glare and hard shadows.';

  @override
  String get onboardingCaptureTip6 =>
      'Hold the phone level, directly above the pill, and avoid glare and hard shadows.';

  @override
  String get nationalTwinBody =>
      'More than one drug shares this imprint and look. Choose one, or photograph the other side.';

  @override
  String get appearanceClippedHint =>
      'The photo is too bright and the color is blown out. Turn the flash off and take it again.';

  @override
  String get appearanceUnreliableHint =>
      'Color and size are uncertain. A color match is for reference only.';

  @override
  String get faceKindLogo =>
      'This side shows a logo. Photograph the imprint on the other side.';

  @override
  String get faceKindScoreOnly =>
      'This side shows only a score line. Photograph the imprint on the other side.';

  @override
  String get faceKindBlank =>
      'This side has no imprint. Photograph the other side.';

  @override
  String get exposureLocked => 'Brightness is locked to this spot.';

  @override
  String get analyzeStepFindPills => 'Step 1/3: Finding pills…';

  @override
  String get analyzeStepReadImprint => 'Step 2/3: Reading imprints…';

  @override
  String get analyzeStepMatchName => 'Step 3/3: Matching names…';

  @override
  String get onboardingLegalTitle => 'Reference only';

  @override
  String get onboardingLegalBody =>
      'PillCheck is not a medical device. Results are for reference. Always confirm with a pharmacist or doctor before taking any medicine.';

  @override
  String get onboardingAgreeLabel => 'I understand and agree.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get analyzePhoto => 'Analyze';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get noResultsYet =>
      'Analyze a photo on Capture. The result shows up here.';

  @override
  String catalogScope(int count) {
    return 'This check covers $count oral medicines. If a drug is not on the list, its name is not shown.';
  }

  @override
  String pillsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pills detected',
      one: '1 pill detected',
    );
    return '$_temp0';
  }

  @override
  String get tapToConfirmHint =>
      'A shown name is the identified result. If several candidates appear, choose one.';

  @override
  String get confirmSelection => 'Save as reference';

  @override
  String get confirmedSaved => 'Reference saved on this device.';

  @override
  String get outsideCatalog => 'Not recognized';

  @override
  String get outsideCatalogHint =>
      'The pill may not be in the database or the photo may be unclear. Retake in better light.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'How we handle photos and data';

  @override
  String get privacyPolicyBody =>
      'PillCheck (kr.sianlab.pillcheck) is operated by Sian Lab.\n\nA photo is sent to our identification server only when you take it or pick it from your gallery. Photos are used only for the analysis and are not stored on the server. We do not require an account.\n\nDrug codes are sent to load DUR information. When you pick a drug from the candidates, the chosen code and the readings are sent, without the photo.\n\nHistory entries you save stay on your device and are not uploaded automatically.\n\nWe do not sell personal data. Contact: quad0623@gmail.com for deletion requests or questions.\n\nThis app is not a medical device. Results are for reference only.';

  @override
  String get privacyPolicyUpdated => 'Last updated: 2026-11-19';

  @override
  String get contactSupport => 'Contact';

  @override
  String get replayOnboarding => 'View intro again';

  @override
  String get resetOnboardingFlag => 'Reset intro (debug)';

  @override
  String get onboardingResetDone => 'Intro will show on next cold start.';

  @override
  String get aboutDisclaimer =>
      'PillCheck does not diagnose, prescribe, or replace professional advice.';

  @override
  String get copyrightNotice => '© 2026 Team SD';

  @override
  String get coDevelopedBy => 'Co-developed by Team SD.';

  @override
  String get agreementStrong => 'Models agree — higher confidence';

  @override
  String get agreementMedium => 'Partial agreement — confirm carefully';

  @override
  String get agreementWeak => 'Split result — your tap confirms';

  @override
  String get imprintLabel => 'Imprint';

  @override
  String drugMeta(String shape, String color) {
    return '$shape · $color';
  }

  @override
  String get fullFrameHintApi =>
      'The photo is sent as taken, without cropping.';

  @override
  String get statusConfirmed => 'Identified';

  @override
  String get statusUnsure => 'Needs your choice';

  @override
  String get statusUnknown => 'Not recognized';

  @override
  String get statusUnknownHint =>
      'This pill may not be in the database or the photo may be unclear.';

  @override
  String pillNumber(int n) {
    return 'Pill $n';
  }

  @override
  String get choicesPrompt => 'Several drugs look alike. Choose one.';

  @override
  String get imprintConflictWarning =>
      'Imprint readers disagree with another signal. Confirm with a professional.';

  @override
  String get durLoadingHint => 'Loading drug safety (DUR) information…';

  @override
  String get durSectionTitle => 'Safety information (DUR)';

  @override
  String get durListedFalse =>
      'No DUR warnings are listed for this product. This does not mean it is safe.';

  @override
  String durSameIngredientProxy(String name) {
    return 'Based on a marketed product with the same ingredient ($name).';
  }

  @override
  String get durMfdsOriginal => 'MFDS original';

  @override
  String get durIngredientFallback => 'this ingredient';

  @override
  String get durGroupFallback => 'the same effect';

  @override
  String get durPlainContraindicationMix =>
      'This ingredient may interact with other medicines. Ask a doctor or pharmacist before combining.';

  @override
  String get durPlainPregnancy =>
      'Do not use if you are pregnant or may become pregnant.';

  @override
  String get durPlainAge =>
      'May not be suitable for certain ages. See the original text below.';

  @override
  String durPlainDoseLimit(String ingr) {
    return '$ingr has a daily limit. Combining products with the same ingredient can exceed it.';
  }

  @override
  String get durPlainDuration => 'Do not use longer than directed.';

  @override
  String get durPlainElderly => 'Use with extra care in older adults.';

  @override
  String durPlainDuplicateEffect(String group) {
    return 'Other medicines with $group may overlap — effects could be excessive.';
  }

  @override
  String get durPlainDoNotSplit =>
      'Swallow whole — do not crush, chew, or split.';

  @override
  String get durPlainAdditive => 'Contains additives some people should avoid.';

  @override
  String get durPlainGeneric => 'See the official text below.';

  @override
  String get durInteractionTitle => 'Drug interaction';

  @override
  String durInteractionBody(String a, String b) {
    return '$a and $b should not be taken together.';
  }

  @override
  String get durDuplicateTitle => 'Duplicate effect';

  @override
  String durDuplicateBody(String group) {
    return 'These medicines may share the same effect ($group).';
  }

  @override
  String get durProductInfoTitle => 'Product information';

  @override
  String get durProductName => 'Product';

  @override
  String get durCompany => 'Company';

  @override
  String get durOtcType => 'Type';

  @override
  String get durDrugClass => 'Class';

  @override
  String get durAppearance => 'Appearance';

  @override
  String get durIngredients => 'Ingredients';

  @override
  String get durStorage => 'Storage';

  @override
  String get durDocEfficacy => 'Efficacy (PDF)';

  @override
  String get durDocUsage => 'Dosage (PDF)';

  @override
  String get durDocCaution => 'Cautions (PDF)';

  @override
  String get durMfdsDetail => 'MFDS detail page';

  @override
  String get linkOpenFailed => 'Could not open link';

  @override
  String get pickFromGallery => 'Choose from gallery';

  @override
  String get chooseAnotherPhoto => 'Choose another photo';

  @override
  String get guideFrameHint => 'Fill this frame with the pills.';

  @override
  String get msgConfirmed =>
      'Identified. Confirm with a pharmacist or doctor before taking it.';

  @override
  String get msgTied =>
      'Several drugs match this side. Choose one, or photograph the other side of the same pill.';

  @override
  String get msgNotRecognized =>
      'Not recognized. It may be outside the list, or the photo may be unclear.';

  @override
  String msgOutsideCatalog(String text) {
    return 'The imprint \"$text\" was read. It is not on the list, so no drug name is shown.';
  }

  @override
  String get msgUnsureRetake =>
      'This side is not clear enough to name the drug. Photograph this pill alone, closer, with light from the side, or shoot the other side.';

  @override
  String get msgSidesDiffer =>
      'These two photos look like different pills. Flip the same pill and try again.';

  @override
  String get hintSmall =>
      'This pill looks small. Photograph that pill alone, larger, in the center.';

  @override
  String get hintBlur => 'The photo looks blurry. Hold steady and retake.';

  @override
  String get scanOtherSide => 'Photograph the other side';

  @override
  String get otherSideTitle => 'Scan the same pill\'s other side';

  @override
  String get otherSideHint =>
      'Keep the same pill and flip it over. Do not use a different pill.';

  @override
  String get takeOtherSidePhoto => 'Take other-side photo';

  @override
  String get retryAction => 'Retry';

  @override
  String get errorTimeout =>
      'The server took too long. Check your connection and try again.';

  @override
  String get errorNetwork =>
      'Could not connect to the server. Check Wi-Fi or mobile data.';

  @override
  String get errorServer =>
      'The service is temporarily unavailable. Please try again.';

  @override
  String get errorOtherSide =>
      'Could not compare the two sides. Please try again.';

  @override
  String get errorMissingPillBox =>
      'This result cannot scan the other side. Analyze the full photo again.';

  @override
  String get serviceStatus => 'Identification service';

  @override
  String get serviceChecking => 'Checking connection…';

  @override
  String get serviceOnline => 'Online';

  @override
  String get serviceOffline => 'Offline — identification may not work';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get errorNoPills =>
      'No pills were found. Move closer, use a plain background, and keep every pill fully visible.';

  @override
  String get saveReferenceTitle => 'Save reference results?';

  @override
  String saveReferenceSummary(int saved, int skipped) {
    return '$saved pill(s) will be saved. $skipped unresolved pill(s) will be skipped.';
  }

  @override
  String get cancelAction => 'Cancel';

  @override
  String get saveReferenceAction => 'Save reference';

  @override
  String referencesSaved(int count) {
    return '$count reference(s) saved on this device.';
  }

  @override
  String get viewHistory => 'View history';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clearHistoryTitle => 'Clear all reference history?';

  @override
  String get clearHistoryBody =>
      'This removes all saved references from this device. It cannot be undone.';

  @override
  String get deleteHistoryTitle => 'Delete this reference?';

  @override
  String get deleteHistoryBody =>
      'This saved reference will be removed from this device.';

  @override
  String get deleteAction => 'Delete';

  @override
  String get undoAction => 'Undo';

  @override
  String get historyDeleted => 'Reference deleted.';

  @override
  String get historyCode => 'Drug code';

  @override
  String get historySavedAt => 'Saved';

  @override
  String get historyReferenceNotice =>
      'Reference only. Confirm the pill with a pharmacist or doctor before taking it.';

  @override
  String get settingsLanguage => 'App language';

  @override
  String get settingsLanguageSubtitle => 'Buttons and on-screen guidance';

  @override
  String get languageSystem => 'Use device language';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChineseSimplified => '简体中文';

  @override
  String get languageChineseTraditional => '繁體中文';

  @override
  String get detectionPreviewTitle => 'Detected pills in photo';

  @override
  String get cameraUnavailable =>
      'Could not open the camera. Choose a photo from your gallery.';

  @override
  String get shapeRound => 'Round';

  @override
  String get shapeOval => 'Oval';

  @override
  String get shapeCapsule => 'Capsule-shaped';

  @override
  String get shapeTriangle => 'Triangle';

  @override
  String get shapeSquare => 'Square';

  @override
  String get shapePentagon => 'Pentagon';

  @override
  String get shapeHexagon => 'Hexagon';

  @override
  String get shapeOctagon => 'Octagon';

  @override
  String get shapeDiamond => 'Diamond';

  @override
  String get colorWhite => 'White';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorLightGreen => 'Light green';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorGray => 'Gray';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorRed => 'Red';

  @override
  String get analyzingOnServer => 'Analyzing on server…';

  @override
  String get analyzeOfflineHint =>
      'Cannot analyze while offline. Check Wi-Fi or mobile data.';

  @override
  String get galleryFrameHintTitle => 'Compare with the guide frame';

  @override
  String get galleryFrameHintBody =>
      'Like the white frame on the Capture tab, keeping the full pill in view helps identification. Choose another photo if needed.';

  @override
  String get galleryFrameHintDismiss => 'OK';

  @override
  String get firstSaveCoachTitle => 'Reference saved';

  @override
  String get firstSaveCoachBody =>
      'Open the History tab to review saved pills. Always confirm the actual pill with a pharmacist or doctor before taking it.';

  @override
  String get durTypeContraindication => 'Contraindication';

  @override
  String get durTypePregnancy => 'Pregnancy & nursing';

  @override
  String get durTypeAge => 'Age restriction';

  @override
  String get durTypeDose => 'Dose & administration';

  @override
  String get durTypeDuration => 'Duration of use';

  @override
  String get durTypeElderly => 'Elderly caution';

  @override
  String get durTypeDuplicate => 'Duplicate ingredient';

  @override
  String get durTypeDoNotSplit => 'Do not split';

  @override
  String get durTypeAdditive => 'Additive effects';

  @override
  String get durTypeGeneric => 'Caution';

  @override
  String get demoFlowTitle => '30-second demo flow';

  @override
  String get demoFlowSubtitle => 'Save → History → Detail';

  @override
  String get demoFlowBody =>
      '1. On Capture, analyze a photo, pick drugs on Results, then tap Save reference.\n2. Open the History tab and tap the item you just saved.\n3. On the detail screen, review drug info and DUR summary.\n\nFor demos: confirm Wi-Fi and that the server is online first.';

  @override
  String get nationalListTitle => 'Candidate from the imprint';

  @override
  String get nationalListBody =>
      'This drug is not in the 4,519 photo list. It was found from the official imprint list and is not confirmed. Compare the official photo with the real pill.';

  @override
  String get choicesPromptSingle =>
      'Check whether this candidate matches the pill.';

  @override
  String get officialPhotoTitle => 'Official photo';

  @override
  String get officialPhotoMissing => 'The official photo could not be loaded.';

  @override
  String get sidesUpdated => 'This pill was updated from the other-side photo.';

  @override
  String get durTabooTitle => 'Ingredients not to combine';

  @override
  String get durTabooBody =>
      'From the official list, including drugs not in this photo. This does not mean the drug is safe.';

  @override
  String get yourPhotoLabel => 'Your photo';

  @override
  String get predictedDrugLabel => 'Predicted drug (official)';

  @override
  String get nationalPairExactHint =>
      'Both imprints matched as a pair on the national list. Compare with the real pill.';

  @override
  String get durUnknownCodesTitle => 'DUR lookup incomplete';

  @override
  String durUnknownCodesBody(String codes) {
    return 'No DUR data for: $codes. This does not mean the drug is safe.';
  }
}
