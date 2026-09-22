// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '拍摄';

  @override
  String get captureHint => '请让药片填满画面，并将手机在上方保持水平。';

  @override
  String get takePhoto => '拍照';

  @override
  String get disclaimer => '仅供参考。服用前请务必向药师或医生确认。';

  @override
  String get resultsTitle => '结果';

  @override
  String get resultsMock => '模拟模式 — 尚未连接 API';

  @override
  String get mockBadge => '演示';

  @override
  String get historyTitle => '记录';

  @override
  String get historyEmpty => '暂无扫描记录。';

  @override
  String get onboardingWelcomeTitle => 'PillCheck 如何使用';

  @override
  String get onboardingWelcomeBody => '我们会根据照片显示最多 3 个候选。需要您点选确认，应用不会替您做决定。';

  @override
  String get onboardingCaptureTitle => '拍摄技巧';

  @override
  String get onboardingCaptureTip1 => '让药片尽量填满画面。';

  @override
  String get onboardingCaptureTip2 => '在药片上方保持手机水平。';

  @override
  String get onboardingCaptureTip3 => '避免眩光和强烈反射。';

  @override
  String get onboardingCaptureTip4 => '明亮、纯色背景最佳。';

  @override
  String get onboardingLegalTitle => '仅供参考';

  @override
  String get onboardingLegalBody => 'PillCheck 不是医疗器械。结果仅供参考。服用前请务必向药师或医生确认。';

  @override
  String get onboardingAgreeLabel => '我已理解并同意。';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingBack => '上一步';

  @override
  String get onboardingStart => '开始';

  @override
  String get analyzePhoto => '分析';

  @override
  String get retakePhoto => '重拍';

  @override
  String get noResultsYet => '在拍摄页拍照并点分析后，此处显示候选。';

  @override
  String catalogScope(int count) {
    return '模型范围：$count 种（仅供参考）';
  }

  @override
  String pillsFound(int count) {
    return '检测到 $count 粒';
  }

  @override
  String get tapToConfirmHint => '点选候选后保存。不会自动确认。';

  @override
  String get confirmSelection => '保存所选';

  @override
  String get confirmedSaved => '已保存到本机记录。';

  @override
  String get outsideCatalog => '无可靠匹配';

  @override
  String get outsideCatalogHint => '可能超出训练范围或照片不清。请在明亮处重拍。';

  @override
  String get settingsTitle => '设置';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyPolicySubtitle => '照片与数据说明';

  @override
  String get privacyPolicyBody =>
      'PillCheck (kr.sianlab.pillcheck) 由 Sian Lab 运营。仅在您点分析时上传照片。无需账号。记录仅存于本机。联系: quad0623@gmail.com。非医疗器械。';

  @override
  String get privacyPolicyUpdated => '更新：2026-09-22';

  @override
  String get contactSupport => '联系';

  @override
  String get replayOnboarding => '再看引导';

  @override
  String get resetOnboardingFlag => '重置引导（调试）';

  @override
  String get onboardingResetDone => '下次启动将显示引导。';

  @override
  String get aboutDisclaimer => '不替代诊断、处方或专业建议。';

  @override
  String get copyrightNotice => '© 2026 Team SD';

  @override
  String get coDevelopedBy => 'Team SD 联合开发。';

  @override
  String get agreementStrong => '模型一致 — 置信度较高';

  @override
  String get agreementMedium => '部分一致 — 请谨慎确认';

  @override
  String get agreementWeak => '结果分歧 — 需您点选确认';

  @override
  String get imprintLabel => '刻印';

  @override
  String drugMeta(String shape, String color) {
    return '$shape · $color';
  }

  @override
  String get cropHintApi => '单粒药占画面70%以上，尽量靠近拍摄。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '拍摄';

  @override
  String get captureHint => '请让药片填满画面，并将手机在上方保持水平。';

  @override
  String get takePhoto => '拍照';

  @override
  String get disclaimer => '仅供参考。服用前请务必向药师或医生确认。';

  @override
  String get resultsTitle => '结果';

  @override
  String get resultsMock => '模拟模式 — 尚未连接 API';

  @override
  String get mockBadge => '演示';

  @override
  String get historyTitle => '记录';

  @override
  String get historyEmpty => '暂无扫描记录。';

  @override
  String get onboardingWelcomeTitle => 'PillCheck 如何使用';

  @override
  String get onboardingWelcomeBody => '我们会根据照片显示最多 3 个候选。需要您点选确认，应用不会替您做决定。';

  @override
  String get onboardingCaptureTitle => '拍摄技巧';

  @override
  String get onboardingCaptureTip1 => '让药片尽量填满画面。';

  @override
  String get onboardingCaptureTip2 => '在药片上方保持手机水平。';

  @override
  String get onboardingCaptureTip3 => '避免眩光和强烈反射。';

  @override
  String get onboardingCaptureTip4 => '明亮、纯色背景最佳。';

  @override
  String get onboardingLegalTitle => '仅供参考';

  @override
  String get onboardingLegalBody => 'PillCheck 不是医疗器械。结果仅供参考。服用前请务必向药师或医生确认。';

  @override
  String get onboardingAgreeLabel => '我已理解并同意。';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingBack => '上一步';

  @override
  String get onboardingStart => '开始';

  @override
  String get analyzePhoto => '分析';

  @override
  String get retakePhoto => '重拍';

  @override
  String get noResultsYet => '在拍摄页拍照并点分析后，此处显示候选。';

  @override
  String catalogScope(int count) {
    return '模型范围：$count 种（仅供参考）';
  }

  @override
  String pillsFound(int count) {
    return '检测到 $count 粒';
  }

  @override
  String get tapToConfirmHint => '点选候选后保存。不会自动确认。';

  @override
  String get confirmSelection => '保存所选';

  @override
  String get confirmedSaved => '已保存到本机记录。';

  @override
  String get outsideCatalog => '无可靠匹配';

  @override
  String get outsideCatalogHint => '可能超出训练范围或照片不清。请在明亮处重拍。';

  @override
  String get settingsTitle => '设置';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyPolicySubtitle => '照片与数据说明';

  @override
  String get privacyPolicyBody =>
      'PillCheck (kr.sianlab.pillcheck) 由 Sian Lab 运营。仅在您点分析时上传照片。无需账号。记录仅存于本机。联系: quad0623@gmail.com。非医疗器械。';

  @override
  String get privacyPolicyUpdated => '更新：2026-09-22';

  @override
  String get contactSupport => '联系';

  @override
  String get replayOnboarding => '再看引导';

  @override
  String get resetOnboardingFlag => '重置引导（调试）';

  @override
  String get onboardingResetDone => '下次启动将显示引导。';

  @override
  String get aboutDisclaimer => '不替代诊断、处方或专业建议。';

  @override
  String get copyrightNotice => '© 2026 Team SD';

  @override
  String get coDevelopedBy => 'Team SD 联合开发。';

  @override
  String get agreementStrong => '模型一致 — 置信度较高';

  @override
  String get agreementMedium => '部分一致 — 请谨慎确认';

  @override
  String get agreementWeak => '结果分歧 — 需您点选确认';

  @override
  String get imprintLabel => '刻印';

  @override
  String drugMeta(String shape, String color) {
    return '$shape · $color';
  }

  @override
  String get cropHintApi => '单粒药占画面70%以上，尽量靠近拍摄。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '拍攝';

  @override
  String get captureHint => '請讓藥片填滿畫面，並將手機在上方保持水平。';

  @override
  String get takePhoto => '拍照';

  @override
  String get disclaimer => '僅供參考。服用前請務必向藥師或醫師確認。';

  @override
  String get resultsTitle => '結果';

  @override
  String get resultsMock => '模擬模式 — 尚未連接 API';

  @override
  String get mockBadge => '演示';

  @override
  String get historyTitle => '紀錄';

  @override
  String get historyEmpty => '尚無掃描紀錄。';

  @override
  String get onboardingWelcomeTitle => 'PillCheck 如何使用';

  @override
  String get onboardingWelcomeBody => '我們會根據照片顯示最多 3 個候選。需要您點選確認，應用不會替您做決定。';

  @override
  String get onboardingCaptureTitle => '拍攝技巧';

  @override
  String get onboardingCaptureTip1 => '讓藥片盡量填滿畫面。';

  @override
  String get onboardingCaptureTip2 => '在藥片上方保持手機水平。';

  @override
  String get onboardingCaptureTip3 => '避免眩光與強烈反射。';

  @override
  String get onboardingCaptureTip4 => '明亮、純色背景最佳。';

  @override
  String get onboardingLegalTitle => '僅供參考';

  @override
  String get onboardingLegalBody => 'PillCheck 不是醫療器材。結果僅供參考。服用前請務必向藥師或醫師確認。';

  @override
  String get onboardingAgreeLabel => '我已理解並同意。';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingBack => '上一步';

  @override
  String get onboardingStart => '開始';

  @override
  String get analyzePhoto => '分析';

  @override
  String get retakePhoto => '重拍';

  @override
  String get noResultsYet => '在拍攝頁拍照並點分析後，此處顯示候選。';

  @override
  String catalogScope(int count) {
    return '模型範圍：$count 種（僅供參考）';
  }

  @override
  String pillsFound(int count) {
    return '偵測到 $count 粒';
  }

  @override
  String get tapToConfirmHint => '點選候選後儲存。不會自動確認。';

  @override
  String get confirmSelection => '儲存所選';

  @override
  String get confirmedSaved => '已儲存到本機紀錄。';

  @override
  String get outsideCatalog => '無可靠匹配';

  @override
  String get outsideCatalogHint => '可能超出訓練範圍或照片不清。請在明亮處重拍。';

  @override
  String get settingsTitle => '設定';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get privacyPolicySubtitle => '照片與資料說明';

  @override
  String get privacyPolicyBody =>
      'PillCheck (kr.sianlab.pillcheck) 由 Sian Lab 營運。僅在您點分析時上傳照片。無需帳號。紀錄僅存於本機。聯絡: quad0623@gmail.com。非醫療器材。';

  @override
  String get privacyPolicyUpdated => '更新：2026-09-22';

  @override
  String get contactSupport => '聯絡';

  @override
  String get replayOnboarding => '再看引導';

  @override
  String get resetOnboardingFlag => '重置引導（偵錯）';

  @override
  String get onboardingResetDone => '下次啟動將顯示引導。';

  @override
  String get aboutDisclaimer => '不替代診斷、處方或專業建議。';

  @override
  String get copyrightNotice => '© 2026 Team SD';

  @override
  String get coDevelopedBy => 'Team SD 聯合開發。';

  @override
  String get agreementStrong => '模型一致 — 置信度較高';

  @override
  String get agreementMedium => '部分一致 — 請謹慎確認';

  @override
  String get agreementWeak => '結果分歧 — 需您點選確認';

  @override
  String get imprintLabel => '刻印';

  @override
  String drugMeta(String shape, String color) {
    return '$shape · $color';
  }

  @override
  String get cropHintApi => '單粒藥占畫面70%以上，盡量靠近拍攝。';
}
