// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '撮影';

  @override
  String get captureHint => '錠剤を中央に大きく入れてください。';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get disclaimer => '参考情報です。服用前に必ず薬剤師または医師に確認してください。';

  @override
  String get resultsTitle => '結果';

  @override
  String get resultsMock => 'モックモード — API未接続';

  @override
  String get mockBadge => 'デモ';

  @override
  String get historyTitle => '履歴';

  @override
  String get historyEmpty => 'スキャン履歴はありません。';

  @override
  String get onboardingWelcomeTitle => 'PillCheckの使い方';

  @override
  String get onboardingWelcomeBody =>
      '写真AIは4,519品目を参照します。似た薬は候補を最大8件まで表示します。結果は参考用で確定ではありません。必要なときだけ選んでください。';

  @override
  String get onboardingCaptureTitle => 'きれいに撮るコツ';

  @override
  String get onboardingCaptureTip1 =>
      '錠剤が中央の枠の半分以上を占めるまで近づいてください。錠剤自体は切れないよう、少し余白を残します。';

  @override
  String get onboardingCaptureTip2 => '錠剤の真上で水平に持ち、刻印がカメラを向くようにしてください。';

  @override
  String get onboardingCaptureTip3 =>
      'フラッシュではなく横から光を当ててください。刻印に浅い影ができると文字が読めます。';

  @override
  String get onboardingCaptureTip4 =>
      '無地の台を使ってください。白い錠は暗い紙、色のついた錠は白い紙が向いています。複数は中央にまとめます。';

  @override
  String get onboardingCaptureTip5 => '1枚に1〜4錠までだと刻印を読み取りやすくなります。';

  @override
  String get captureCoachLine =>
      '1枚1〜4錠\n模様のない暗い面 · 真上から水平に\n近づける · フラッシュオフ\n均一な光 · 反射と濃い影を避ける';

  @override
  String get onboardingCaptureTip6 => '錠剤の真上から水平に構え、反射と濃い影を避けてください。';

  @override
  String get nationalTwinBody => '同じ刻印・外観の薬がほかにもあります。候補から選ぶか、裏面を撮ってください。';

  @override
  String get appearanceClippedHint => '明るすぎて色が飛んでいます。フラッシュをオフにして撮り直してください。';

  @override
  String get appearanceUnreliableHint => '色・大きさの測定が不確かです。色の一致は参考程度にしてください。';

  @override
  String get faceKindLogo => 'ロゴ面です。刻印のある裏面を撮ってください。';

  @override
  String get faceKindScoreOnly => '割線だけの面です。刻印のある裏面を撮ってください。';

  @override
  String get faceKindBlank => '刻印のない面です。裏面を撮ってください。';

  @override
  String get exposureLocked => 'この位置の明るさに固定しました。';

  @override
  String get analyzeStepFindPills => '1/3 錠の位置を検出中…';

  @override
  String get analyzeStepReadImprint => '2/3 刻印を読み取り中…';

  @override
  String get analyzeStepMatchName => '3/3 名称を照合中…';

  @override
  String get onboardingLegalTitle => '参考情報について';

  @override
  String get onboardingLegalBody =>
      'PillCheckは医療機器ではありません。結果は参考用です。服用前に必ず薬剤師または医師に確認してください。';

  @override
  String get onboardingAgreeLabel => '内容を理解し、同意します。';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingStart => 'はじめる';

  @override
  String get analyzePhoto => '分析';

  @override
  String get retakePhoto => '撮り直す';

  @override
  String get noResultsYet => '撮影タブで写真を撮り、分析をタップすると候補が表示されます。';

  @override
  String catalogScope(int count) {
    return '学習範囲: $count品目（参考）';
  }

  @override
  String pillsFound(int count) {
    return '錠剤 $count個を検出';
  }

  @override
  String get tapToConfirmHint => '名前が出ていれば識別結果です。候補が複数あれば一つ選んでください。';

  @override
  String get confirmSelection => '参考記録を保存';

  @override
  String get confirmedSaved => 'この端末に参考記録を保存しました。';

  @override
  String get outsideCatalog => '一致なし';

  @override
  String get outsideCatalogHint => '学習範囲外か、写真が不鮮明な可能性があります。明るい場所で再撮影してください。';

  @override
  String get settingsTitle => '設定';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get privacyPolicySubtitle => '写真とデータの取り扱い';

  @override
  String get privacyPolicyBody =>
      'PillCheck (kr.sianlab.pillcheck) は Sian Lab が運営します。分析時のみサーバーに画像を送信します。アカウント不要。確定履歴は端末内のみ。問い合わせ: quad0623@gmail.com。医療機器ではありません。';

  @override
  String get privacyPolicyUpdated => '最終更新: 2026-09-22';

  @override
  String get contactSupport => 'お問い合わせ';

  @override
  String get replayOnboarding => 'はじめの説明を見る';

  @override
  String get resetOnboardingFlag => '説明をリセット（デバッグ）';

  @override
  String get onboardingResetDone => '次回起動時に説明が表示されます。';

  @override
  String get aboutDisclaimer => '診断・処方・専門家の助言に代わるものではありません。';

  @override
  String get copyrightNotice => '© 2026 Team SD';

  @override
  String get coDevelopedBy => 'Team SD 共同開発。';

  @override
  String get agreementStrong => 'モデル一致 — 信頼度が高い';

  @override
  String get agreementMedium => '部分一致 — 慎重に確認';

  @override
  String get agreementWeak => '分裂結果 — タップで確定';

  @override
  String get imprintLabel => '刻印';

  @override
  String drugMeta(String shape, String color) {
    return '$shape · $color';
  }

  @override
  String get fullFrameHintApi => '写真はそのまま送り、切り取りません。';

  @override
  String get statusConfirmed => '識別済み';

  @override
  String get statusUnsure => '選択が必要';

  @override
  String get statusUnknown => '識別不可';

  @override
  String get statusUnknownHint => 'データベースにないか、写真が不鮮明な可能性があります。';

  @override
  String pillNumber(int n) {
    return '錠剤 $n';
  }

  @override
  String get choicesPrompt => '複数の薬が一致 — 1つ選んでください:';

  @override
  String get imprintConflictWarning => '刻印と他の信号が一致しません。専門家に確認してください。';

  @override
  String get durLoadingHint => 'DUR安全情報を読み込み中…';

  @override
  String get durSectionTitle => '安全情報 (DUR)';

  @override
  String get durListedFalse => '登録されたDUR注意情報がありません。安全である意味ではありません。';

  @override
  String durSameIngredientProxy(String name) {
    return '同一成分の販売中製品($name)に基づく情報です。';
  }

  @override
  String get durMfdsOriginal => 'MFDS原文';

  @override
  String get durIngredientFallback => 'この成分';

  @override
  String get durGroupFallback => '同じ効果';

  @override
  String get durPlainContraindicationMix =>
      '他の薬と併用できない成分です。併用前に医師または薬剤師に相談してください。';

  @override
  String get durPlainPregnancy => '妊娠中または妊娠の可能性がある場合は使用しないでください。';

  @override
  String get durPlainAge => '特定の年齢層には適さない場合があります。下記原文を確認してください。';

  @override
  String durPlainDoseLimit(String ingr) {
    return '$ingrには1日の上限があります。同成分の製品を併用すると過量になる可能性があります。';
  }

  @override
  String get durPlainDuration => '指示された期間より長く使用しないでください。';

  @override
  String get durPlainElderly => '高齢者は副作用に注意が必要です。';

  @override
  String durPlainDuplicateEffect(String group) {
    return '同じ効果($group)の薬と併用すると効果が重なる可能性があります。';
  }

  @override
  String get durPlainDoNotSplit => '割ったり噛んだりせず、そのまま飲みください。';

  @override
  String get durPlainAdditive => '添加物に敏感な方は注意が必要です。';

  @override
  String get durPlainGeneric => '下記の公式原文を確認してください。';

  @override
  String get durInteractionTitle => '併用禁忌';

  @override
  String durInteractionBody(String a, String b) {
    return '$aと$bは一緒に服用しないでください。';
  }

  @override
  String get durDuplicateTitle => '効能重複';

  @override
  String durDuplicateBody(String group) {
    return '効果が重なる可能性($group)。';
  }

  @override
  String get durProductInfoTitle => '製品情報';

  @override
  String get durProductName => '製品名';

  @override
  String get durCompany => '会社';

  @override
  String get durOtcType => '区分';

  @override
  String get durDrugClass => '分類';

  @override
  String get durAppearance => '性状';

  @override
  String get durIngredients => '成分';

  @override
  String get durStorage => '保管';

  @override
  String get durDocEfficacy => '効能 (PDF)';

  @override
  String get durDocUsage => '用法 (PDF)';

  @override
  String get durDocCaution => '注意 (PDF)';

  @override
  String get durMfdsDetail => 'MFDS詳細';

  @override
  String get linkOpenFailed => 'リンクを開けませんでした';

  @override
  String get pickFromGallery => 'ギャラリーから選ぶ';

  @override
  String get chooseAnotherPhoto => '別の写真を選ぶ';

  @override
  String get guideFrameHint => '錠剤がこの枠を埋めるように';

  @override
  String get msgConfirmed => '識別しました。服用前に薬剤師または医師に確認してください。';

  @override
  String get msgTied => 'この面に一致する薬が複数あります。1つ選ぶか、同じ錠の裏面を撮ってください。';

  @override
  String get msgNotRecognized => '識別できません。一覧にないか、写真が不鮮明な可能性があります。';

  @override
  String msgOutsideCatalog(String text) {
    return '刻印「$text」は読み取れましたが、参照リストにありません。薬品名は表示しません。';
  }

  @override
  String get msgUnsureRetake =>
      'この面だけでは薬品名を確定できません。その錠だけをより近く、横からの光で撮り直すか、裏面を撮ってください。';

  @override
  String get msgSidesDiffer => '2枚が別の錠剤に見えます。同じ錠を裏返して撮り直してください。';

  @override
  String get hintSmall => '錠剤が小さく写っています。その錠だけを中央に大きく撮り直してください。';

  @override
  String get hintBlur => '写真がぼけています。固定して撮り直してください。';

  @override
  String get scanOtherSide => '裏面を撮影';

  @override
  String get otherSideTitle => '同じ錠剤の裏面を撮影';

  @override
  String get otherSideHint => '同じ錠剤を裏返してください。別の錠剤を撮らないでください。';

  @override
  String get takeOtherSidePhoto => '裏面を撮る';

  @override
  String get retryAction => '再試行';

  @override
  String get errorTimeout => 'サーバーの応答が遅れています。接続を確認して再試行してください。';

  @override
  String get errorNetwork => 'サーバーに接続できません。通信状態を確認してください。';

  @override
  String get errorServer => 'サービスを一時的に利用できません。後でもう一度お試しください。';

  @override
  String get errorOtherSide => '両面を比較できませんでした。再試行してください。';

  @override
  String get errorMissingPillBox => 'この結果では裏面を撮影できません。写真全体を再分析してください。';

  @override
  String get serviceStatus => '識別サービス';

  @override
  String get serviceChecking => '接続を確認中…';

  @override
  String get serviceOnline => 'オンライン';

  @override
  String get serviceOffline => 'オフライン — 識別できない場合があります';

  @override
  String get removePhoto => '写真を削除';

  @override
  String get errorNoPills => '錠剤が見つかりません。近づいて、無地の台で錠剤全体が見えるように撮ってください。';

  @override
  String get saveReferenceTitle => '参考記録として保存しますか？';

  @override
  String saveReferenceSummary(int saved, int skipped) {
    return '$saved件を保存し、未解決の$skipped件はスキップします。';
  }

  @override
  String get cancelAction => 'キャンセル';

  @override
  String get saveReferenceAction => '参考記録を保存';

  @override
  String referencesSaved(int count) {
    return '参考記録を$count件保存しました。';
  }

  @override
  String get viewHistory => '履歴を見る';

  @override
  String get clearHistory => '履歴をすべて削除';

  @override
  String get clearHistoryTitle => '参考履歴をすべて削除しますか？';

  @override
  String get clearHistoryBody => 'この端末の参考履歴がすべて削除され、元に戻せません。';

  @override
  String get deleteHistoryTitle => 'この参考記録を削除しますか？';

  @override
  String get deleteHistoryBody => 'この端末から参考記録を削除します。';

  @override
  String get deleteAction => '削除';

  @override
  String get undoAction => '元に戻す';

  @override
  String get historyDeleted => '参考記録を削除しました。';

  @override
  String get historyCode => '薬品コード';

  @override
  String get historySavedAt => '保存日時';

  @override
  String get historyReferenceNotice => '参考情報です。服用前に薬剤師または医師に実物を確認してください。';

  @override
  String get settingsLanguage => 'アプリの言語';

  @override
  String get settingsLanguageSubtitle => 'ボタンと案内文';

  @override
  String get languageSystem => '端末の設定に従う';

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
  String get detectionPreviewTitle => '写真で見つかった錠剤';

  @override
  String get cameraUnavailable => 'カメラを開けません。ギャラリーから写真を選んでください。';

  @override
  String get shapeRound => '円形';

  @override
  String get shapeOval => '楕円形';

  @override
  String get shapeCapsule => '長方形';

  @override
  String get shapeTriangle => '三角形';

  @override
  String get shapeSquare => '四角形';

  @override
  String get shapePentagon => '五角形';

  @override
  String get shapeHexagon => '六角形';

  @override
  String get shapeOctagon => '八角形';

  @override
  String get shapeDiamond => '菱形';

  @override
  String get colorWhite => '白';

  @override
  String get colorPink => 'ピンク';

  @override
  String get colorYellow => '黄';

  @override
  String get colorOrange => 'オレンジ';

  @override
  String get colorLightGreen => '黄緑';

  @override
  String get colorGreen => '緑';

  @override
  String get colorBlue => '青';

  @override
  String get colorPurple => '紫';

  @override
  String get colorBrown => '茶';

  @override
  String get colorGray => '灰';

  @override
  String get colorBlack => '黒';

  @override
  String get colorRed => '赤';

  @override
  String get analyzingOnServer => 'サーバーで分析中…';

  @override
  String get analyzeOfflineHint => 'オフラインのため分析できません。Wi-Fiまたはモバイルデータを確認してください。';

  @override
  String get galleryFrameHintTitle => 'ガイド枠と比べてみてください';

  @override
  String get galleryFrameHintBody =>
      '撮影タブの白い枠のように、錠剤全体が写っていると識別しやすくなります。必要なら別の写真を選んでください。';

  @override
  String get galleryFrameHintDismiss => 'OK';

  @override
  String get firstSaveCoachTitle => '参考記録を保存しました';

  @override
  String get firstSaveCoachBody =>
      '「記録」タブで保存した錠剤を再度確認できます。服用前は必ず薬剤師や医師に実物を確認してください。';

  @override
  String get durTypeContraindication => '併用禁忌';

  @override
  String get durTypePregnancy => '妊婦・授乳';

  @override
  String get durTypeAge => '年齢制限';

  @override
  String get durTypeDose => '用量・投与';

  @override
  String get durTypeDuration => '投与期間';

  @override
  String get durTypeElderly => '高齢者注意';

  @override
  String get durTypeDuplicate => '成分重複';

  @override
  String get durTypeDoNotSplit => '分割禁止';

  @override
  String get durTypeAdditive => '副作用増強';

  @override
  String get durTypeGeneric => '注意';

  @override
  String get demoFlowTitle => '30秒デモの流れ';

  @override
  String get demoFlowSubtitle => '保存 → 記録 → 詳細';

  @override
  String get demoFlowBody =>
      '1. 撮影タブで写真を分析し、結果で薬を選んで「参考記録を保存」をタップします。\n2. 「記録」タブを開き、保存した項目をタップします。\n3. 詳細画面で薬情報とDUR概要を確認します。\n\nデモ前にWi-Fiとサーバー接続を確認してください。';

  @override
  String get nationalListTitle => '刻印から見つけた候補';

  @override
  String get nationalListBody =>
      '写真識別リスト（4,519種）にはありません。公的な刻印情報から見つけた候補で、確定ではありません。公式写真と実物を比べてください。';

  @override
  String get choicesPromptSingle => 'この候補が実物と同じか確認してください。';

  @override
  String get officialPhotoTitle => '公的な公式写真';

  @override
  String get officialPhotoMissing => '公式写真を読み込めませんでした。';

  @override
  String get sidesUpdated => '裏面の写真でこの錠剤の結果を更新しました。';

  @override
  String get durTabooTitle => '併用しない成分';

  @override
  String get durTabooBody => '公的基準です。この写真にない薬も含みます。安全という意味ではありません。';

  @override
  String get yourPhotoLabel => 'あなたの写真';

  @override
  String get predictedDrugLabel => '予測した薬（公式）';

  @override
  String get nationalPairExactHint => '表裏の刻印が一組として一致しました。実物と公式写真を比べてください。';

  @override
  String get durUnknownCodesTitle => 'DUR情報なし';

  @override
  String durUnknownCodesBody(String codes) {
    return '次のコードのDUR結果がありません: $codes。安全という意味ではありません。';
  }
}
