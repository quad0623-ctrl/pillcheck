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
  String get mockBadge => '데모';

  @override
  String get historyTitle => '기록';

  @override
  String get historyEmpty => '아직 스캔 기록이 없습니다.';

  @override
  String get onboardingWelcomeTitle => 'PillCheck 이용 방법';

  @override
  String get onboardingWelcomeBody =>
      '사진으로 찾은 약 후보를 최대 3개까지 보여 드립니다. 확정은 직접 탭해야 합니다. 앱이 대신 결정하지 않습니다.';

  @override
  String get onboardingCaptureTitle => '잘 찍는 방법';

  @override
  String get onboardingCaptureTip1 => '알약이 화면을 가득 채우도록 찍어 주세요.';

  @override
  String get onboardingCaptureTip2 => '휴대폰을 알약 위에서 수평으로 들어 주세요.';

  @override
  String get onboardingCaptureTip3 => '빛 반사·플래시 반사를 피해 주세요.';

  @override
  String get onboardingCaptureTip4 => '밝고 단색 바닥이 가장 좋습니다.';

  @override
  String get onboardingLegalTitle => '참고용 안내';

  @override
  String get onboardingLegalBody =>
      'PillCheck는 의료기기가 아닙니다. 결과는 참고용이며, 복용 전 반드시 약사나 의사에게 확인하세요.';

  @override
  String get onboardingAgreeLabel => '내용을 이해했으며 동의합니다.';

  @override
  String get onboardingNext => '다음';

  @override
  String get onboardingBack => '이전';

  @override
  String get onboardingStart => '시작하기';

  @override
  String get analyzePhoto => '분석하기';

  @override
  String get retakePhoto => '다시 찍기';

  @override
  String get noResultsYet => '촬영 탭에서 사진을 찍고 분석하기를 누르면 후보가 여기에 표시됩니다.';

  @override
  String catalogScope(int count) {
    return '학습 범위: $count종 (참고용)';
  }

  @override
  String pillsFound(int count) {
    return '알약 $count개를 찾았습니다.';
  }

  @override
  String get tapToConfirmHint => '후보를 탭해 선택한 뒤 저장하세요. 자동 확정하지 않습니다.';

  @override
  String get confirmSelection => '선택한 약 저장';

  @override
  String get confirmedSaved => '기록 탭에 저장했습니다 (이 기기만).';

  @override
  String get outsideCatalog => '확실한 일치 없음';

  @override
  String get outsideCatalogHint =>
      '학습 범위 밖이거나 사진이 불명확할 수 있습니다. 밝은 곳에서 다시 촬영해 주세요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get privacyPolicySubtitle => '사진·데이터 처리 안내';

  @override
  String get privacyPolicyBody =>
      'PillCheck(kr.sianlab.pillcheck)는 Sian Lab이 운영합니다.\n\n분석하기를 누를 때만 식별 서버로 사진이 전송됩니다(데모 빌드는 예외). 계정은 필요 없습니다.\n\n확정한 기록은 기기에만 저장되며 자동 업로드하지 않습니다.\n\n문의·삭제 요청: quad0623@gmail.com\n\n의료기기가 아니며 결과는 참고용입니다.';

  @override
  String get privacyPolicyUpdated => '최종 수정: 2026-09-22';

  @override
  String get contactSupport => '문의';

  @override
  String get replayOnboarding => '안내 다시 보기';

  @override
  String get resetOnboardingFlag => '온보딩 초기화 (디버그)';

  @override
  String get onboardingResetDone => '앱을 다시 실행하면 안내가 표시됩니다.';

  @override
  String get aboutDisclaimer => 'PillCheck는 진단·처방·전문가 상담을 대체하지 않습니다.';

  @override
  String get copyrightNotice => '© 2026 Team SD';

  @override
  String get coDevelopedBy => 'Team SD 공동 제작.';

  @override
  String get agreementStrong => '모델 일치 — 신뢰도 높음';

  @override
  String get agreementMedium => '부분 일치 — 신중히 확인';

  @override
  String get agreementWeak => '분열 결과 — 탭으로 확정';

  @override
  String get imprintLabel => '각인';

  @override
  String drugMeta(String shape, String color) {
    return '$shape · $color';
  }

  @override
  String get cropHintApi => '알약 1개가 화면의 70% 이상 차도록 가까이 촬영하세요.';
}
