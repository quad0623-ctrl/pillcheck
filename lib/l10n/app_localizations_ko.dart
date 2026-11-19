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
  String get captureHint => '알약 한 개 이상을 촬영하세요.';

  @override
  String get takePhoto => '사진 촬영';

  @override
  String get disclaimer => '참고용입니다. 복용 전 약사나 의사에게 확인하세요.';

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
      '사진 AI는 4,519종을 참고합니다. 비슷하면 후보를 최대 8개까지 보여 주며, 결과는 참고용이지 확정이 아닙니다. 필요할 때만 직접 고르세요.';

  @override
  String get onboardingCaptureTitle => '잘 찍는 방법';

  @override
  String get onboardingCaptureTip1 => '어둡고 무늬 없는 바닥(검은 종이나 천)에서 촬영하세요.';

  @override
  String get onboardingCaptureTip2 => '휴대폰을 알약 바로 위에서 수평으로 들고 촬영하세요.';

  @override
  String get onboardingCaptureTip3 => '각 알약이 선명하게 보일 만큼 가까이 촬영하세요.';

  @override
  String get onboardingCaptureTip4 => '밝고 고른 조명에서 촬영하세요.';

  @override
  String get onboardingCaptureTip5 => '알약 한 개 이상을 촬영하세요.';

  @override
  String get captureCoachLine =>
      '어둡고 무늬 없는 바닥(검은 종이나 천)에서 촬영하세요.\n휴대폰을 알약 바로 위에서 수평으로 들고 촬영하세요.\n각 알약이 선명하게 보일 만큼 가까이 촬영하세요.\n밝고 고른 조명에서 촬영하세요.\n빛 반사와 진한 그림자는 피하세요.';

  @override
  String get onboardingCaptureTip6 => '빛 반사와 진한 그림자는 피하세요.';

  @override
  String get nationalTwinBody =>
      '같은 각인·생김새의 약이 더 있습니다. 후보 중에서 고르거나 반대쪽을 찍어 주세요.';

  @override
  String get appearanceClippedHint => '너무 밝아서 색이 날아갔습니다. 플래시를 끄고 다시 찍어 주세요.';

  @override
  String get appearanceUnreliableHint =>
      '색·크기 측정이 불확실합니다. 색이 비슷하다는 판단은 참고만 하세요.';

  @override
  String get faceKindLogo => '로고 면입니다. 각인이 있는 반대쪽을 찍어 주세요.';

  @override
  String get faceKindScoreOnly => '분할선만 있는 면입니다. 각인이 있는 반대쪽을 찍어 주세요.';

  @override
  String get faceKindBlank => '각인이 없는 면입니다. 반대쪽을 찍어 주세요.';

  @override
  String get exposureLocked => '이 위치의 밝기로 고정했습니다.';

  @override
  String get analyzeStepFindPills => '1/3 알약 위치 찾는 중…';

  @override
  String get analyzeStepReadImprint => '2/3 각인 읽는 중…';

  @override
  String get analyzeStepMatchName => '3/3 이름 맞추는 중…';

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
  String get noResultsYet => '촬영에서 사진을 분석하면 결과가 여기에 나옵니다.';

  @override
  String catalogScope(int count) {
    return '사진으로 확인하는 약은 $count종입니다. 목록에 없으면 이름을 보여 주지 않습니다.';
  }

  @override
  String pillsFound(int count) {
    return '알약 $count개를 찾았습니다.';
  }

  @override
  String get tapToConfirmHint => '이름이 보이면 식별된 결과입니다. 후보가 여러 개면 하나를 고르세요.';

  @override
  String get confirmSelection => '참고 기록 저장';

  @override
  String get confirmedSaved => '이 기기에 참고 기록을 저장했습니다.';

  @override
  String get outsideCatalog => '식별되지 않음';

  @override
  String get outsideCatalogHint =>
      '데이터베이스에 없거나 사진이 불명확할 수 있습니다. 밝은 곳에서 다시 촬영해 주세요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get privacyPolicySubtitle => '사진·데이터 처리 안내';

  @override
  String get privacyPolicyBody =>
      'PillCheck(kr.sianlab.pillcheck)는 Sian Lab이 운영합니다.\n\n알약 사진을 촬영하거나 갤러리에서 고를 때만 그 사진이 식별 서버로 전송됩니다. 사진은 분석에만 쓰고 서버에 저장하지 않습니다. 계정은 필요 없습니다.\n\nDUR 정보를 불러오기 위해 약품 코드를 서버로 보냅니다. 후보 중에서 약을 고르면 고른 약 코드와 판독 결과를 보냅니다(사진 없음).\n\n저장한 기록은 기기에만 남고 자동으로 업로드하지 않습니다.\n\n문의·삭제 요청: quad0623@gmail.com\n\n의료기기가 아니며 결과는 참고용입니다.';

  @override
  String get privacyPolicyUpdated => '최종 수정: 2026-11-19';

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
  String get fullFrameHintApi => '사진은 자르지 않고 그대로 보냅니다.';

  @override
  String get statusConfirmed => '식별됨';

  @override
  String get statusUnsure => '선택 필요';

  @override
  String get statusUnknown => '식별 불가';

  @override
  String get statusUnknownHint => '데이터베이스에 없거나 사진이 불명확할 수 있습니다.';

  @override
  String pillNumber(int n) {
    return '알약 $n';
  }

  @override
  String get choicesPrompt => '비슷한 약이 여러 개입니다. 하나를 고르세요.';

  @override
  String get imprintConflictWarning => '각인 판독과 다른 신호가 충돌합니다. 전문가에게 확인하세요.';

  @override
  String get durLoadingHint => '의약품 안전(DUR) 정보를 불러오는 중…';

  @override
  String get durSectionTitle => '안전 정보 (DUR)';

  @override
  String get durListedFalse => '이 약품에 등록된 DUR 주의 정보가 없습니다. 안전하다는 뜻이 아닙니다.';

  @override
  String durSameIngredientProxy(String name) {
    return '같은 성분의 판매 중인 제품($name) 기준 정보입니다.';
  }

  @override
  String get durMfdsOriginal => '식약처 원문';

  @override
  String get durIngredientFallback => '이 성분';

  @override
  String get durGroupFallback => '같은 효과';

  @override
  String get durPlainContraindicationMix =>
      '함께 먹으면 안 되는 약이 있는 성분입니다. 다른 약과 같이 드시기 전에 의사나 약사와 상의하세요.';

  @override
  String get durPlainPregnancy => '임신 중이거나 임신 가능성이 있으면 먹으면 안 되는 약입니다.';

  @override
  String get durPlainAge => '특정 나이대에는 쓰면 안 되는 약입니다. 아래 원문을 확인하세요.';

  @override
  String durPlainDoseLimit(String ingr) {
    return '$ingr은(는) 하루에 먹을 수 있는 최대량이 정해진 성분입니다. 같은 성분이 든 다른 약과 함께 먹으면 양이 너무 많아질 수 있어요.';
  }

  @override
  String get durPlainDuration => '오래 계속 먹으면 안 되는 약입니다. 정해진 기간보다 길게 드시지 마세요.';

  @override
  String get durPlainElderly => '어르신은 부작용이 더 잘 생길 수 있어 조심해서 드셔야 하는 약입니다.';

  @override
  String durPlainDuplicateEffect(String group) {
    return '같은 종류의 효과($group)를 내는 다른 약과 함께 먹으면 효과가 겹쳐 지나칠 수 있습니다.';
  }

  @override
  String get durPlainDoNotSplit => '쪼개거나 부수거나 씹지 말고 통째로 삼키세요.';

  @override
  String get durPlainAdditive => '특정 첨가물에 민감한 분은 주의가 필요한 성분이 들어 있습니다.';

  @override
  String get durPlainGeneric => '아래 공식 원문을 확인하세요.';

  @override
  String get durInteractionTitle => '병용금기';

  @override
  String durInteractionBody(String a, String b) {
    return '$a 성분과 $b 성분은 함께 드시면 안 됩니다.';
  }

  @override
  String get durDuplicateTitle => '효능군중복';

  @override
  String durDuplicateBody(String group) {
    return '효과가 겹칠 수 있는 약($group)입니다.';
  }

  @override
  String get durProductInfoTitle => '약품 정보';

  @override
  String get durProductName => '제품명';

  @override
  String get durCompany => '업체';

  @override
  String get durOtcType => '구분';

  @override
  String get durDrugClass => '분류';

  @override
  String get durAppearance => '성상';

  @override
  String get durIngredients => '성분·함량';

  @override
  String get durStorage => '보관';

  @override
  String get durDocEfficacy => '효능·효과 (PDF)';

  @override
  String get durDocUsage => '용법·용량 (PDF)';

  @override
  String get durDocCaution => '사용상 주의 (PDF)';

  @override
  String get durMfdsDetail => '식약처 상세정보';

  @override
  String get linkOpenFailed => '링크를 열 수 없습니다';

  @override
  String get pickFromGallery => '갤러리에서 선택';

  @override
  String get chooseAnotherPhoto => '다른 사진 선택';

  @override
  String get guideFrameHint => '알약이 이 칸을 채우게 찍어 주세요.';

  @override
  String get msgConfirmed => '식별되었습니다. 복용 전 약사나 의사에게 확인하세요.';

  @override
  String get msgTied => '이 면과 맞는 약이 여러 개입니다. 하나를 고르거나, 같은 알약의 반대쪽을 찍어 주세요.';

  @override
  String get msgNotRecognized => '식별되지 않았습니다. 목록에 없거나 사진이 불명확할 수 있습니다.';

  @override
  String msgOutsideCatalog(String text) {
    return '각인 \"$text\"는 읽혔습니다. 목록에 없어 약 이름은 보여 주지 않습니다.';
  }

  @override
  String get msgUnsureRetake =>
      '이 면만으로는 약품명을 확정할 수 없습니다. 그 알만 더 가까이, 옆 불빛으로 다시 찍거나 반대쪽을 찍어 주세요.';

  @override
  String get msgSidesDiffer => '두 사진이 서로 다른 알약으로 보입니다. 같은 알약을 뒤집어 다시 찍어 주세요.';

  @override
  String get hintSmall => '알약이 작게 보입니다. 그 알만 가운데에 더 크게 다시 찍어 주세요.';

  @override
  String get hintBlur => '사진이 흐립니다. 고정한 뒤 다시 찍어 주세요.';

  @override
  String get scanOtherSide => '반대쪽 촬영하기';

  @override
  String get otherSideTitle => '같은 알약의 반대쪽 촬영';

  @override
  String get otherSideHint => '지금 알약을 그대로 뒤집어 주세요. 다른 알약을 찍으면 안 됩니다.';

  @override
  String get takeOtherSidePhoto => '반대쪽 사진 촬영';

  @override
  String get retryAction => '다시 시도';

  @override
  String get errorTimeout => '서버 응답이 늦습니다. 연결 상태를 확인하고 다시 시도하세요.';

  @override
  String get errorNetwork => '서버에 연결할 수 없습니다. Wi-Fi 또는 모바일 데이터를 확인하세요.';

  @override
  String get errorServer => '서비스를 일시적으로 이용할 수 없습니다. 잠시 후 다시 시도하세요.';

  @override
  String get errorOtherSide => '앞·뒷면을 비교하지 못했습니다. 다시 시도하세요.';

  @override
  String get errorMissingPillBox => '이 결과에서는 반대쪽을 촬영할 수 없습니다. 전체 사진을 다시 분석하세요.';

  @override
  String get serviceStatus => '식별 서비스';

  @override
  String get serviceChecking => '연결 상태 확인 중…';

  @override
  String get serviceOnline => '정상 연결';

  @override
  String get serviceOffline => '연결 안 됨 — 식별이 동작하지 않을 수 있습니다';

  @override
  String get removePhoto => '사진 지우기';

  @override
  String get errorNoPills =>
      '알약을 찾지 못했습니다. 더 가까이, 무늬 없는 바닥에서 알약 전체가 보이게 찍어 주세요.';

  @override
  String get saveReferenceTitle => '참고 기록으로 저장할까요?';

  @override
  String saveReferenceSummary(int saved, int skipped) {
    return '$saved개는 저장하고, 해결되지 않은 $skipped개는 건너뜁니다.';
  }

  @override
  String get cancelAction => '취소';

  @override
  String get saveReferenceAction => '참고 기록 저장';

  @override
  String referencesSaved(int count) {
    return '참고 기록 $count개를 이 기기에 저장했습니다.';
  }

  @override
  String get viewHistory => '기록 보기';

  @override
  String get clearHistory => '기록 전체 삭제';

  @override
  String get clearHistoryTitle => '참고 기록을 모두 삭제할까요?';

  @override
  String get clearHistoryBody => '이 기기에 저장된 참고 기록이 모두 삭제되며 되돌릴 수 없습니다.';

  @override
  String get deleteHistoryTitle => '이 참고 기록을 삭제할까요?';

  @override
  String get deleteHistoryBody => '이 기기에서 해당 참고 기록을 삭제합니다.';

  @override
  String get deleteAction => '삭제';

  @override
  String get undoAction => '실행 취소';

  @override
  String get historyDeleted => '참고 기록을 삭제했습니다.';

  @override
  String get historyCode => '약품 코드';

  @override
  String get historySavedAt => '저장 시각';

  @override
  String get historyReferenceNotice => '참고용 정보입니다. 복용 전 약사나 의사에게 실제 알약을 확인하세요.';

  @override
  String get settingsLanguage => '앱 언어';

  @override
  String get settingsLanguageSubtitle => '버튼과 안내 문장';

  @override
  String get languageSystem => '기기 설정 따름';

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
  String get detectionPreviewTitle => '사진에서 찾은 알약';

  @override
  String get cameraUnavailable => '카메라를 열 수 없습니다. 갤러리에서 사진을 선택해 주세요.';

  @override
  String get shapeRound => '원형';

  @override
  String get shapeOval => '타원형';

  @override
  String get shapeCapsule => '장방형';

  @override
  String get shapeTriangle => '삼각형';

  @override
  String get shapeSquare => '사각형';

  @override
  String get shapePentagon => '오각형';

  @override
  String get shapeHexagon => '육각형';

  @override
  String get shapeOctagon => '팔각형';

  @override
  String get shapeDiamond => '마름모형';

  @override
  String get colorWhite => '하양';

  @override
  String get colorPink => '분홍';

  @override
  String get colorYellow => '노랑';

  @override
  String get colorOrange => '주황';

  @override
  String get colorLightGreen => '연두';

  @override
  String get colorGreen => '초록';

  @override
  String get colorBlue => '파랑';

  @override
  String get colorPurple => '보라';

  @override
  String get colorBrown => '갈색';

  @override
  String get colorGray => '회색';

  @override
  String get colorBlack => '검정';

  @override
  String get colorRed => '빨강';

  @override
  String get analyzingOnServer => '서버에서 분석 중…';

  @override
  String get analyzeOfflineHint =>
      '서버에 연결되지 않아 분석할 수 없습니다. Wi-Fi 또는 데이터 연결을 확인하세요.';

  @override
  String get galleryFrameHintTitle => '가이드와 비교해 보세요';

  @override
  String get galleryFrameHintBody =>
      '촬영 탭의 흰색 프레임처럼 알약 전체가 보이면 식별이 더 잘 됩니다. 필요하면 사진을 다시 고르세요.';

  @override
  String get galleryFrameHintDismiss => '확인';

  @override
  String get firstSaveCoachTitle => '참고 기록이 저장됐어요';

  @override
  String get firstSaveCoachBody =>
      '「기록」 탭에서 저장한 알약을 다시 볼 수 있습니다. 복용 전에는 약사·의사에게 실제 알약을 꼭 확인하세요.';

  @override
  String get durTypeContraindication => '병용금기';

  @override
  String get durTypePregnancy => '임부·수유';

  @override
  String get durTypeAge => '연령 제한';

  @override
  String get durTypeDose => '용량·투여';

  @override
  String get durTypeDuration => '투여 기간';

  @override
  String get durTypeElderly => '노인 주의';

  @override
  String get durTypeDuplicate => '중복 성분';

  @override
  String get durTypeDoNotSplit => '분할 금지';

  @override
  String get durTypeAdditive => '부작용 증가';

  @override
  String get durTypeGeneric => '주의';

  @override
  String get demoFlowTitle => '30초 시연 흐름';

  @override
  String get demoFlowSubtitle => '저장 → 기록 → 상세';

  @override
  String get demoFlowBody =>
      '1. 촬영 탭에서 사진을 분석한 뒤, 결과에서 약을 선택하고 「참고 기록 저장」을 누릅니다.\n2. 「기록」 탭을 열어 방금 저장한 항목을 탭합니다.\n3. 상세 화면에서 약 정보·DUR 요약을 확인합니다.\n\n시연용: Wi-Fi 연결과 서버 온라인 상태를 먼저 확인하세요.';

  @override
  String get nationalListTitle => '각인으로 찾은 후보';

  @override
  String get nationalListBody =>
      '사진 식별 목록(4,519종)에는 없습니다. 식약처 각인 정보로 찾은 후보이며 확정이 아닙니다. 공식 사진과 실제 알약을 비교하세요.';

  @override
  String get choicesPromptSingle => '이 후보가 실제 알약과 같은지 확인해 주세요.';

  @override
  String get officialPhotoTitle => '식약처 공식 사진';

  @override
  String get officialPhotoMissing => '공식 사진을 불러오지 못했습니다.';

  @override
  String get sidesUpdated => '반대쪽 사진으로 이 알약 결과를 갱신했습니다.';

  @override
  String get durTabooTitle => '함께 복용 금기 성분';

  @override
  String get durTabooBody => '식약처 기준이며, 이 사진에 없는 약도 포함됩니다. 안전하다는 뜻이 아닙니다.';

  @override
  String get yourPhotoLabel => '내 사진';

  @override
  String get predictedDrugLabel => '예측한 약 (식약처 공식)';

  @override
  String get nationalPairExactHint =>
      '앞·뒤 각인이 한 쌍으로 일치했습니다. 실제 알약과 공식 사진을 꼭 비교하세요.';

  @override
  String get durUnknownCodesTitle => 'DUR 정보 없음';

  @override
  String durUnknownCodesBody(String codes) {
    return '다음 코드에 대한 DUR 조회 결과가 없습니다: $codes. 안전하다는 뜻이 아닙니다.';
  }
}
