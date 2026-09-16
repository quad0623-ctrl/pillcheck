// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '촬영';

  @override
  String get captureHint => '알약이 화면을 채우도록 찍어 주세요. 휴대폰을 위에서 수평으로 들어 주세요.';

  @override
  String get takePhoto => '사진 촬영';

  @override
  String get disclaimer => '이 결과는 참고용입니다. 복용 전 반드시 약사나 의사에게 확인하세요.';

  @override
  String get resultsTitle => '결과';

  @override
  String get resultsMock => '목(mock) 모드 — API가 아직 연결되지 않았습니다.';

  @override
  String get historyTitle => '기록';

  @override
  String get historyEmpty => '아직 스캔 기록이 없습니다.';
}
