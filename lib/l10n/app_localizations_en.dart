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
  String get captureHint =>
      'Fill the frame with pills. Hold the phone flat above them.';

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
      'We show up to three possible matches from your photo. You tap to confirm — we never decide for you.';

  @override
  String get onboardingCaptureTitle => 'Tips for a clear photo';

  @override
  String get onboardingCaptureTip1 => 'Fill the frame with the pill.';

  @override
  String get onboardingCaptureTip2 => 'Hold the phone flat above the pill.';

  @override
  String get onboardingCaptureTip3 => 'Avoid glare and harsh reflections.';

  @override
  String get onboardingCaptureTip4 => 'A plain, light surface works best.';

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
      'Take a photo on the Capture tab and tap Analyze to see candidates here.';

  @override
  String catalogScope(int count) {
    return 'Model scope: $count drug types (reference only)';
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
      'Tap a candidate to select it, then confirm. We never auto-confirm.';

  @override
  String get confirmSelection => 'Save confirmed choice';

  @override
  String get confirmedSaved => 'Saved to History on this device.';

  @override
  String get outsideCatalog => 'No confident match';

  @override
  String get outsideCatalogHint =>
      'The pill may be outside the trained catalog or the photo may be unclear. Retake in better light.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'How we handle photos and data';

  @override
  String get privacyPolicyBody =>
      'PillCheck (kr.sianlab.pillcheck) is operated by Sian Lab.\n\nPhotos you capture are sent to our identification server only when you tap Analyze, unless Demo mode is enabled in your build. We do not require an account.\n\nHistory entries you confirm are stored locally on your device and are not uploaded automatically.\n\nWe do not sell personal data. Contact: quad0623@gmail.com for deletion requests or questions.\n\nThis app is not a medical device. Results are for reference only.';

  @override
  String get privacyPolicyUpdated => 'Last updated: 2026-09-22';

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
  String get cropHintApi =>
      'Fill the frame with one pill (70%+ of image) for best results.';
}
