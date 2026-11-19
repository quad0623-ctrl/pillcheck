import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PillCheck'**
  String get appTitle;

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get captureTitle;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of one or more pills.'**
  String get captureHint;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'For reference only. Confirm with a pharmacist or doctor before taking anything.'**
  String get disclaimer;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get resultsTitle;

  /// No description provided for @resultsMock.
  ///
  /// In en, this message translates to:
  /// **'Mock mode — API not connected yet.'**
  String get resultsMock;

  /// No description provided for @mockBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get mockBadge;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scans yet.'**
  String get historyEmpty;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'How PillCheck works'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Photo AI references 4,519 drugs. If several look alike, we show up to 8 candidates. Results are for reference only—not a final diagnosis. You choose when needed.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips for a clear photo'**
  String get onboardingCaptureTitle;

  /// No description provided for @onboardingCaptureTip1.
  ///
  /// In en, this message translates to:
  /// **'Use a dark, plain surface (black paper or cloth).'**
  String get onboardingCaptureTip1;

  /// No description provided for @onboardingCaptureTip2.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone straight above the pills.'**
  String get onboardingCaptureTip2;

  /// No description provided for @onboardingCaptureTip3.
  ///
  /// In en, this message translates to:
  /// **'Move close enough that each pill is clearly visible.'**
  String get onboardingCaptureTip3;

  /// No description provided for @onboardingCaptureTip4.
  ///
  /// In en, this message translates to:
  /// **'Use bright, even light when you shoot.'**
  String get onboardingCaptureTip4;

  /// No description provided for @onboardingCaptureTip5.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of one or more pills.'**
  String get onboardingCaptureTip5;

  /// No description provided for @captureCoachLine.
  ///
  /// In en, this message translates to:
  /// **'Shoot on a dark, plain surface (black paper or cloth).\nHold the phone straight above the pills.\nMove close enough that each pill is clearly visible.\nUse bright, even light when you shoot.\nAvoid glare and hard shadows.'**
  String get captureCoachLine;

  /// No description provided for @onboardingCaptureTip6.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone level, directly above the pill, and avoid glare and hard shadows.'**
  String get onboardingCaptureTip6;

  /// No description provided for @nationalTwinBody.
  ///
  /// In en, this message translates to:
  /// **'More than one drug shares this imprint and look. Choose one, or photograph the other side.'**
  String get nationalTwinBody;

  /// No description provided for @appearanceClippedHint.
  ///
  /// In en, this message translates to:
  /// **'The photo is too bright and the color is blown out. Turn the flash off and take it again.'**
  String get appearanceClippedHint;

  /// No description provided for @appearanceUnreliableHint.
  ///
  /// In en, this message translates to:
  /// **'Color and size are uncertain. A color match is for reference only.'**
  String get appearanceUnreliableHint;

  /// No description provided for @faceKindLogo.
  ///
  /// In en, this message translates to:
  /// **'This side shows a logo. Photograph the imprint on the other side.'**
  String get faceKindLogo;

  /// No description provided for @faceKindScoreOnly.
  ///
  /// In en, this message translates to:
  /// **'This side shows only a score line. Photograph the imprint on the other side.'**
  String get faceKindScoreOnly;

  /// No description provided for @faceKindBlank.
  ///
  /// In en, this message translates to:
  /// **'This side has no imprint. Photograph the other side.'**
  String get faceKindBlank;

  /// No description provided for @exposureLocked.
  ///
  /// In en, this message translates to:
  /// **'Brightness is locked to this spot.'**
  String get exposureLocked;

  /// No description provided for @analyzeStepFindPills.
  ///
  /// In en, this message translates to:
  /// **'Step 1/3: Finding pills…'**
  String get analyzeStepFindPills;

  /// No description provided for @analyzeStepReadImprint.
  ///
  /// In en, this message translates to:
  /// **'Step 2/3: Reading imprints…'**
  String get analyzeStepReadImprint;

  /// No description provided for @analyzeStepMatchName.
  ///
  /// In en, this message translates to:
  /// **'Step 3/3: Matching names…'**
  String get analyzeStepMatchName;

  /// No description provided for @onboardingLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference only'**
  String get onboardingLegalTitle;

  /// No description provided for @onboardingLegalBody.
  ///
  /// In en, this message translates to:
  /// **'PillCheck is not a medical device. Results are for reference. Always confirm with a pharmacist or doctor before taking any medicine.'**
  String get onboardingLegalBody;

  /// No description provided for @onboardingAgreeLabel.
  ///
  /// In en, this message translates to:
  /// **'I understand and agree.'**
  String get onboardingAgreeLabel;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @analyzePhoto.
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get analyzePhoto;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakePhoto;

  /// No description provided for @noResultsYet.
  ///
  /// In en, this message translates to:
  /// **'Analyze a photo on Capture. The result shows up here.'**
  String get noResultsYet;

  /// No description provided for @catalogScope.
  ///
  /// In en, this message translates to:
  /// **'This check covers {count} oral medicines. If a drug is not on the list, its name is not shown.'**
  String catalogScope(int count);

  /// No description provided for @pillsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pill detected} other{{count} pills detected}}'**
  String pillsFound(int count);

  /// No description provided for @tapToConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'A shown name is the identified result. If several candidates appear, choose one.'**
  String get tapToConfirmHint;

  /// No description provided for @confirmSelection.
  ///
  /// In en, this message translates to:
  /// **'Save as reference'**
  String get confirmSelection;

  /// No description provided for @confirmedSaved.
  ///
  /// In en, this message translates to:
  /// **'Reference saved on this device.'**
  String get confirmedSaved;

  /// No description provided for @outsideCatalog.
  ///
  /// In en, this message translates to:
  /// **'Not recognized'**
  String get outsideCatalog;

  /// No description provided for @outsideCatalogHint.
  ///
  /// In en, this message translates to:
  /// **'The pill may not be in the database or the photo may be unclear. Retake in better light.'**
  String get outsideCatalogHint;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How we handle photos and data'**
  String get privacyPolicySubtitle;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'PillCheck (kr.sianlab.pillcheck) is operated by Sian Lab.\n\nA photo is sent to our identification server only when you take it or pick it from your gallery. Photos are used only for the analysis and are not stored on the server. We do not require an account.\n\nDrug codes are sent to load DUR information. When you pick a drug from the candidates, the chosen code and the readings are sent, without the photo.\n\nHistory entries you save stay on your device and are not uploaded automatically.\n\nWe do not sell personal data. Contact: quad0623@gmail.com for deletion requests or questions.\n\nThis app is not a medical device. Results are for reference only.'**
  String get privacyPolicyBody;

  /// No description provided for @privacyPolicyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 2026-11-19'**
  String get privacyPolicyUpdated;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactSupport;

  /// No description provided for @replayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'View intro again'**
  String get replayOnboarding;

  /// No description provided for @resetOnboardingFlag.
  ///
  /// In en, this message translates to:
  /// **'Reset intro (debug)'**
  String get resetOnboardingFlag;

  /// No description provided for @onboardingResetDone.
  ///
  /// In en, this message translates to:
  /// **'Intro will show on next cold start.'**
  String get onboardingResetDone;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'PillCheck does not diagnose, prescribe, or replace professional advice.'**
  String get aboutDisclaimer;

  /// No description provided for @copyrightNotice.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Team SD'**
  String get copyrightNotice;

  /// No description provided for @coDevelopedBy.
  ///
  /// In en, this message translates to:
  /// **'Co-developed by Team SD.'**
  String get coDevelopedBy;

  /// No description provided for @agreementStrong.
  ///
  /// In en, this message translates to:
  /// **'Models agree — higher confidence'**
  String get agreementStrong;

  /// No description provided for @agreementMedium.
  ///
  /// In en, this message translates to:
  /// **'Partial agreement — confirm carefully'**
  String get agreementMedium;

  /// No description provided for @agreementWeak.
  ///
  /// In en, this message translates to:
  /// **'Split result — your tap confirms'**
  String get agreementWeak;

  /// No description provided for @imprintLabel.
  ///
  /// In en, this message translates to:
  /// **'Imprint'**
  String get imprintLabel;

  /// No description provided for @drugMeta.
  ///
  /// In en, this message translates to:
  /// **'{shape} · {color}'**
  String drugMeta(String shape, String color);

  /// No description provided for @fullFrameHintApi.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent as taken, without cropping.'**
  String get fullFrameHintApi;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Identified'**
  String get statusConfirmed;

  /// No description provided for @statusUnsure.
  ///
  /// In en, this message translates to:
  /// **'Needs your choice'**
  String get statusUnsure;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not recognized'**
  String get statusUnknown;

  /// No description provided for @statusUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'This pill may not be in the database or the photo may be unclear.'**
  String get statusUnknownHint;

  /// No description provided for @pillNumber.
  ///
  /// In en, this message translates to:
  /// **'Pill {n}'**
  String pillNumber(int n);

  /// No description provided for @choicesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Several drugs look alike. Choose one.'**
  String get choicesPrompt;

  /// No description provided for @imprintConflictWarning.
  ///
  /// In en, this message translates to:
  /// **'Imprint readers disagree with another signal. Confirm with a professional.'**
  String get imprintConflictWarning;

  /// No description provided for @durLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Loading drug safety (DUR) information…'**
  String get durLoadingHint;

  /// No description provided for @durSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety information (DUR)'**
  String get durSectionTitle;

  /// No description provided for @durListedFalse.
  ///
  /// In en, this message translates to:
  /// **'No DUR warnings are listed for this product. This does not mean it is safe.'**
  String get durListedFalse;

  /// No description provided for @durSameIngredientProxy.
  ///
  /// In en, this message translates to:
  /// **'Based on a marketed product with the same ingredient ({name}).'**
  String durSameIngredientProxy(String name);

  /// No description provided for @durMfdsOriginal.
  ///
  /// In en, this message translates to:
  /// **'MFDS original'**
  String get durMfdsOriginal;

  /// No description provided for @durIngredientFallback.
  ///
  /// In en, this message translates to:
  /// **'this ingredient'**
  String get durIngredientFallback;

  /// No description provided for @durGroupFallback.
  ///
  /// In en, this message translates to:
  /// **'the same effect'**
  String get durGroupFallback;

  /// No description provided for @durPlainContraindicationMix.
  ///
  /// In en, this message translates to:
  /// **'This ingredient may interact with other medicines. Ask a doctor or pharmacist before combining.'**
  String get durPlainContraindicationMix;

  /// No description provided for @durPlainPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Do not use if you are pregnant or may become pregnant.'**
  String get durPlainPregnancy;

  /// No description provided for @durPlainAge.
  ///
  /// In en, this message translates to:
  /// **'May not be suitable for certain ages. See the original text below.'**
  String get durPlainAge;

  /// No description provided for @durPlainDoseLimit.
  ///
  /// In en, this message translates to:
  /// **'{ingr} has a daily limit. Combining products with the same ingredient can exceed it.'**
  String durPlainDoseLimit(String ingr);

  /// No description provided for @durPlainDuration.
  ///
  /// In en, this message translates to:
  /// **'Do not use longer than directed.'**
  String get durPlainDuration;

  /// No description provided for @durPlainElderly.
  ///
  /// In en, this message translates to:
  /// **'Use with extra care in older adults.'**
  String get durPlainElderly;

  /// No description provided for @durPlainDuplicateEffect.
  ///
  /// In en, this message translates to:
  /// **'Other medicines with {group} may overlap — effects could be excessive.'**
  String durPlainDuplicateEffect(String group);

  /// No description provided for @durPlainDoNotSplit.
  ///
  /// In en, this message translates to:
  /// **'Swallow whole — do not crush, chew, or split.'**
  String get durPlainDoNotSplit;

  /// No description provided for @durPlainAdditive.
  ///
  /// In en, this message translates to:
  /// **'Contains additives some people should avoid.'**
  String get durPlainAdditive;

  /// No description provided for @durPlainGeneric.
  ///
  /// In en, this message translates to:
  /// **'See the official text below.'**
  String get durPlainGeneric;

  /// No description provided for @durInteractionTitle.
  ///
  /// In en, this message translates to:
  /// **'Drug interaction'**
  String get durInteractionTitle;

  /// No description provided for @durInteractionBody.
  ///
  /// In en, this message translates to:
  /// **'{a} and {b} should not be taken together.'**
  String durInteractionBody(String a, String b);

  /// No description provided for @durDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate effect'**
  String get durDuplicateTitle;

  /// No description provided for @durDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'These medicines may share the same effect ({group}).'**
  String durDuplicateBody(String group);

  /// No description provided for @durProductInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Product information'**
  String get durProductInfoTitle;

  /// No description provided for @durProductName.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get durProductName;

  /// No description provided for @durCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get durCompany;

  /// No description provided for @durOtcType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get durOtcType;

  /// No description provided for @durDrugClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get durDrugClass;

  /// No description provided for @durAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get durAppearance;

  /// No description provided for @durIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get durIngredients;

  /// No description provided for @durStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get durStorage;

  /// No description provided for @durDocEfficacy.
  ///
  /// In en, this message translates to:
  /// **'Efficacy (PDF)'**
  String get durDocEfficacy;

  /// No description provided for @durDocUsage.
  ///
  /// In en, this message translates to:
  /// **'Dosage (PDF)'**
  String get durDocUsage;

  /// No description provided for @durDocCaution.
  ///
  /// In en, this message translates to:
  /// **'Cautions (PDF)'**
  String get durDocCaution;

  /// No description provided for @durMfdsDetail.
  ///
  /// In en, this message translates to:
  /// **'MFDS detail page'**
  String get durMfdsDetail;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get linkOpenFailed;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get pickFromGallery;

  /// No description provided for @chooseAnotherPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose another photo'**
  String get chooseAnotherPhoto;

  /// No description provided for @guideFrameHint.
  ///
  /// In en, this message translates to:
  /// **'Fill this frame with the pills.'**
  String get guideFrameHint;

  /// No description provided for @msgConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Identified. Confirm with a pharmacist or doctor before taking it.'**
  String get msgConfirmed;

  /// No description provided for @msgTied.
  ///
  /// In en, this message translates to:
  /// **'Several drugs match this side. Choose one, or photograph the other side of the same pill.'**
  String get msgTied;

  /// No description provided for @msgNotRecognized.
  ///
  /// In en, this message translates to:
  /// **'Not recognized. It may be outside the list, or the photo may be unclear.'**
  String get msgNotRecognized;

  /// No description provided for @msgOutsideCatalog.
  ///
  /// In en, this message translates to:
  /// **'The imprint \"{text}\" was read. It is not on the list, so no drug name is shown.'**
  String msgOutsideCatalog(String text);

  /// No description provided for @msgUnsureRetake.
  ///
  /// In en, this message translates to:
  /// **'This side is not clear enough to name the drug. Photograph this pill alone, closer, with light from the side, or shoot the other side.'**
  String get msgUnsureRetake;

  /// No description provided for @msgSidesDiffer.
  ///
  /// In en, this message translates to:
  /// **'These two photos look like different pills. Flip the same pill and try again.'**
  String get msgSidesDiffer;

  /// No description provided for @hintSmall.
  ///
  /// In en, this message translates to:
  /// **'This pill looks small. Photograph that pill alone, larger, in the center.'**
  String get hintSmall;

  /// No description provided for @hintBlur.
  ///
  /// In en, this message translates to:
  /// **'The photo looks blurry. Hold steady and retake.'**
  String get hintBlur;

  /// No description provided for @scanOtherSide.
  ///
  /// In en, this message translates to:
  /// **'Photograph the other side'**
  String get scanOtherSide;

  /// No description provided for @otherSideTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the same pill\'s other side'**
  String get otherSideTitle;

  /// No description provided for @otherSideHint.
  ///
  /// In en, this message translates to:
  /// **'Keep the same pill and flip it over. Do not use a different pill.'**
  String get otherSideHint;

  /// No description provided for @takeOtherSidePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take other-side photo'**
  String get takeOtherSidePhoto;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long. Check your connection and try again.'**
  String get errorTimeout;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Check Wi-Fi or mobile data.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again.'**
  String get errorServer;

  /// No description provided for @errorOtherSide.
  ///
  /// In en, this message translates to:
  /// **'Could not compare the two sides. Please try again.'**
  String get errorOtherSide;

  /// No description provided for @errorMissingPillBox.
  ///
  /// In en, this message translates to:
  /// **'This result cannot scan the other side. Analyze the full photo again.'**
  String get errorMissingPillBox;

  /// No description provided for @serviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Identification service'**
  String get serviceStatus;

  /// No description provided for @serviceChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking connection…'**
  String get serviceChecking;

  /// No description provided for @serviceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get serviceOnline;

  /// No description provided for @serviceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — identification may not work'**
  String get serviceOffline;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @errorNoPills.
  ///
  /// In en, this message translates to:
  /// **'No pills were found. Move closer, use a plain background, and keep every pill fully visible.'**
  String get errorNoPills;

  /// No description provided for @saveReferenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Save reference results?'**
  String get saveReferenceTitle;

  /// No description provided for @saveReferenceSummary.
  ///
  /// In en, this message translates to:
  /// **'{saved} pill(s) will be saved. {skipped} unresolved pill(s) will be skipped.'**
  String saveReferenceSummary(int saved, int skipped);

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @saveReferenceAction.
  ///
  /// In en, this message translates to:
  /// **'Save reference'**
  String get saveReferenceAction;

  /// No description provided for @referencesSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} reference(s) saved on this device.'**
  String referencesSaved(int count);

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get viewHistory;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all reference history?'**
  String get clearHistoryTitle;

  /// No description provided for @clearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'This removes all saved references from this device. It cannot be undone.'**
  String get clearHistoryBody;

  /// No description provided for @deleteHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this reference?'**
  String get deleteHistoryTitle;

  /// No description provided for @deleteHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'This saved reference will be removed from this device.'**
  String get deleteHistoryBody;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reference deleted.'**
  String get historyDeleted;

  /// No description provided for @historyCode.
  ///
  /// In en, this message translates to:
  /// **'Drug code'**
  String get historyCode;

  /// No description provided for @historySavedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get historySavedAt;

  /// No description provided for @historyReferenceNotice.
  ///
  /// In en, this message translates to:
  /// **'Reference only. Confirm the pill with a pharmacist or doctor before taking it.'**
  String get historyReferenceNotice;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buttons and on-screen guidance'**
  String get settingsLanguageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get languageSystem;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageChineseSimplified.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageChineseSimplified;

  /// No description provided for @languageChineseTraditional.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get languageChineseTraditional;

  /// No description provided for @detectionPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Detected pills in photo'**
  String get detectionPreviewTitle;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera. Choose a photo from your gallery.'**
  String get cameraUnavailable;

  /// No description provided for @shapeRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get shapeRound;

  /// No description provided for @shapeOval.
  ///
  /// In en, this message translates to:
  /// **'Oval'**
  String get shapeOval;

  /// No description provided for @shapeCapsule.
  ///
  /// In en, this message translates to:
  /// **'Capsule-shaped'**
  String get shapeCapsule;

  /// No description provided for @shapeTriangle.
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get shapeTriangle;

  /// No description provided for @shapeSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get shapeSquare;

  /// No description provided for @shapePentagon.
  ///
  /// In en, this message translates to:
  /// **'Pentagon'**
  String get shapePentagon;

  /// No description provided for @shapeHexagon.
  ///
  /// In en, this message translates to:
  /// **'Hexagon'**
  String get shapeHexagon;

  /// No description provided for @shapeOctagon.
  ///
  /// In en, this message translates to:
  /// **'Octagon'**
  String get shapeOctagon;

  /// No description provided for @shapeDiamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get shapeDiamond;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorLightGreen.
  ///
  /// In en, this message translates to:
  /// **'Light green'**
  String get colorLightGreen;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @colorGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get colorGray;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @analyzingOnServer.
  ///
  /// In en, this message translates to:
  /// **'Analyzing on server…'**
  String get analyzingOnServer;

  /// No description provided for @analyzeOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Cannot analyze while offline. Check Wi-Fi or mobile data.'**
  String get analyzeOfflineHint;

  /// No description provided for @galleryFrameHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare with the guide frame'**
  String get galleryFrameHintTitle;

  /// No description provided for @galleryFrameHintBody.
  ///
  /// In en, this message translates to:
  /// **'Like the white frame on the Capture tab, keeping the full pill in view helps identification. Choose another photo if needed.'**
  String get galleryFrameHintBody;

  /// No description provided for @galleryFrameHintDismiss.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get galleryFrameHintDismiss;

  /// No description provided for @firstSaveCoachTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference saved'**
  String get firstSaveCoachTitle;

  /// No description provided for @firstSaveCoachBody.
  ///
  /// In en, this message translates to:
  /// **'Open the History tab to review saved pills. Always confirm the actual pill with a pharmacist or doctor before taking it.'**
  String get firstSaveCoachBody;

  /// No description provided for @durTypeContraindication.
  ///
  /// In en, this message translates to:
  /// **'Contraindication'**
  String get durTypeContraindication;

  /// No description provided for @durTypePregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy & nursing'**
  String get durTypePregnancy;

  /// No description provided for @durTypeAge.
  ///
  /// In en, this message translates to:
  /// **'Age restriction'**
  String get durTypeAge;

  /// No description provided for @durTypeDose.
  ///
  /// In en, this message translates to:
  /// **'Dose & administration'**
  String get durTypeDose;

  /// No description provided for @durTypeDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration of use'**
  String get durTypeDuration;

  /// No description provided for @durTypeElderly.
  ///
  /// In en, this message translates to:
  /// **'Elderly caution'**
  String get durTypeElderly;

  /// No description provided for @durTypeDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate ingredient'**
  String get durTypeDuplicate;

  /// No description provided for @durTypeDoNotSplit.
  ///
  /// In en, this message translates to:
  /// **'Do not split'**
  String get durTypeDoNotSplit;

  /// No description provided for @durTypeAdditive.
  ///
  /// In en, this message translates to:
  /// **'Additive effects'**
  String get durTypeAdditive;

  /// No description provided for @durTypeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get durTypeGeneric;

  /// No description provided for @demoFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'30-second demo flow'**
  String get demoFlowTitle;

  /// No description provided for @demoFlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save → History → Detail'**
  String get demoFlowSubtitle;

  /// No description provided for @demoFlowBody.
  ///
  /// In en, this message translates to:
  /// **'1. On Capture, analyze a photo, pick drugs on Results, then tap Save reference.\n2. Open the History tab and tap the item you just saved.\n3. On the detail screen, review drug info and DUR summary.\n\nFor demos: confirm Wi-Fi and that the server is online first.'**
  String get demoFlowBody;

  /// No description provided for @nationalListTitle.
  ///
  /// In en, this message translates to:
  /// **'Candidate from the imprint'**
  String get nationalListTitle;

  /// No description provided for @nationalListBody.
  ///
  /// In en, this message translates to:
  /// **'This drug is not in the 4,519 photo list. It was found from the official imprint list and is not confirmed. Compare the official photo with the real pill.'**
  String get nationalListBody;

  /// No description provided for @choicesPromptSingle.
  ///
  /// In en, this message translates to:
  /// **'Check whether this candidate matches the pill.'**
  String get choicesPromptSingle;

  /// No description provided for @officialPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Official photo'**
  String get officialPhotoTitle;

  /// No description provided for @officialPhotoMissing.
  ///
  /// In en, this message translates to:
  /// **'The official photo could not be loaded.'**
  String get officialPhotoMissing;

  /// No description provided for @sidesUpdated.
  ///
  /// In en, this message translates to:
  /// **'This pill was updated from the other-side photo.'**
  String get sidesUpdated;

  /// No description provided for @durTabooTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients not to combine'**
  String get durTabooTitle;

  /// No description provided for @durTabooBody.
  ///
  /// In en, this message translates to:
  /// **'From the official list, including drugs not in this photo. This does not mean the drug is safe.'**
  String get durTabooBody;

  /// No description provided for @yourPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get yourPhotoLabel;

  /// No description provided for @predictedDrugLabel.
  ///
  /// In en, this message translates to:
  /// **'Predicted drug (official)'**
  String get predictedDrugLabel;

  /// No description provided for @nationalPairExactHint.
  ///
  /// In en, this message translates to:
  /// **'Both imprints matched as a pair on the national list. Compare with the real pill.'**
  String get nationalPairExactHint;

  /// No description provided for @durUnknownCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'DUR lookup incomplete'**
  String get durUnknownCodesTitle;

  /// No description provided for @durUnknownCodesBody.
  ///
  /// In en, this message translates to:
  /// **'No DUR data for: {codes}. This does not mean the drug is safe.'**
  String durUnknownCodesBody(String codes);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
