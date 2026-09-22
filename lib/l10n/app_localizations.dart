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
  /// **'Fill the frame with pills. Hold the phone flat above them.'**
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
  /// **'We show up to three possible matches from your photo. You tap to confirm — we never decide for you.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips for a clear photo'**
  String get onboardingCaptureTitle;

  /// No description provided for @onboardingCaptureTip1.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with the pill.'**
  String get onboardingCaptureTip1;

  /// No description provided for @onboardingCaptureTip2.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone flat above the pill.'**
  String get onboardingCaptureTip2;

  /// No description provided for @onboardingCaptureTip3.
  ///
  /// In en, this message translates to:
  /// **'Avoid glare and harsh reflections.'**
  String get onboardingCaptureTip3;

  /// No description provided for @onboardingCaptureTip4.
  ///
  /// In en, this message translates to:
  /// **'A plain, light surface works best.'**
  String get onboardingCaptureTip4;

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
  /// **'Take a photo on the Capture tab and tap Analyze to see candidates here.'**
  String get noResultsYet;

  /// No description provided for @catalogScope.
  ///
  /// In en, this message translates to:
  /// **'Model scope: {count} drug types (reference only)'**
  String catalogScope(int count);

  /// No description provided for @pillsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pill detected} other{{count} pills detected}}'**
  String pillsFound(int count);

  /// No description provided for @tapToConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a candidate to select it, then confirm. We never auto-confirm.'**
  String get tapToConfirmHint;

  /// No description provided for @confirmSelection.
  ///
  /// In en, this message translates to:
  /// **'Save confirmed choice'**
  String get confirmSelection;

  /// No description provided for @confirmedSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to History on this device.'**
  String get confirmedSaved;

  /// No description provided for @outsideCatalog.
  ///
  /// In en, this message translates to:
  /// **'No confident match'**
  String get outsideCatalog;

  /// No description provided for @outsideCatalogHint.
  ///
  /// In en, this message translates to:
  /// **'The pill may be outside the trained catalog or the photo may be unclear. Retake in better light.'**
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
  /// **'PillCheck (kr.sianlab.pillcheck) is operated by Sian Lab.\n\nPhotos you capture are sent to our identification server only when you tap Analyze, unless Demo mode is enabled in your build. We do not require an account.\n\nHistory entries you confirm are stored locally on your device and are not uploaded automatically.\n\nWe do not sell personal data. Contact: quad0623@gmail.com for deletion requests or questions.\n\nThis app is not a medical device. Results are for reference only.'**
  String get privacyPolicyBody;

  /// No description provided for @privacyPolicyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 2026-09-22'**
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

  /// No description provided for @cropHintApi.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with one pill (70%+ of image) for best results.'**
  String get cropHintApi;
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
