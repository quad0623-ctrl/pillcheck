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
  String get captureHint => '錠剤が画面いっぱいになるように撮影してください。上から水平に持ってください。';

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
      '写真から最大3件の候補を表示します。確定はご自身でタップしてください。アプリが代わりに決めません。';

  @override
  String get onboardingCaptureTitle => 'きれいに撮るコツ';

  @override
  String get onboardingCaptureTip1 => '錠剤が画面いっぱいになるように撮影してください。';

  @override
  String get onboardingCaptureTip2 => '上から水平にスマートフォンを持ってください。';

  @override
  String get onboardingCaptureTip3 => '光の反射やフラッシュの反射を避けてください。';

  @override
  String get onboardingCaptureTip4 => '明るい無地の背景が最適です。';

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
  String get tapToConfirmHint => '候補をタップして選択し、保存してください。自動確定しません。';

  @override
  String get confirmSelection => '選択を保存';

  @override
  String get confirmedSaved => '履歴に保存しました（この端末のみ）。';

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
  String get cropHintApi => '1錠が画面の70%以上になるよう近接撮影してください。';
}
