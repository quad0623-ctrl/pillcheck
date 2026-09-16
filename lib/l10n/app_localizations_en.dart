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
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No scans yet.';
}
