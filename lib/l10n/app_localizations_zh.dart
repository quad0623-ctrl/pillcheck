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
  String get captureHint => '让药片在画面中央拍得大一些。';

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
  String get onboardingWelcomeBody =>
      '照片 AI 参考 4,519 种药品。相似时最多显示 8 个候选。结果仅供参考，不是最终结论。需要时由您选择。';

  @override
  String get onboardingCaptureTitle => '拍摄技巧';

  @override
  String get onboardingCaptureTip1 => '靠近，直到药片占满中央框的一半以上。药片本身不要被裁切，只留一点边。';

  @override
  String get onboardingCaptureTip2 => '在药片正上方保持手机水平，让刻印对着镜头。';

  @override
  String get onboardingCaptureTip3 => '用侧面的光，不要用闪光灯。刻印有浅浅的影子时，文字才容易读出。';

  @override
  String get onboardingCaptureTip4 => '用没有花纹的台面。白色药片配深色纸，有颜色的药片配白纸。多粒药请聚在中央。';

  @override
  String get onboardingCaptureTip5 => '每张照片 1~4 粒药更容易读清印字。';

  @override
  String get captureCoachLine =>
      '每张 1~4 粒\n深色无花纹表面 · 正上方水平拍摄\n靠近 · 关闭闪光灯\n光线均匀 · 避免反光和硬阴影';

  @override
  String get onboardingCaptureTip6 => '将手机放在药片正上方并保持水平，避免反光和硬阴影。';

  @override
  String get nationalTwinBody => '有多种药的刻印和外观相同。请从候选中选择，或拍摄另一面。';

  @override
  String get appearanceClippedHint => '照片过亮，颜色发白。请关闭闪光灯后重拍。';

  @override
  String get appearanceUnreliableHint => '颜色和大小测量不确定。颜色相近只作参考。';

  @override
  String get faceKindLogo => '这一面是商标。请拍摄有刻印的另一面。';

  @override
  String get faceKindScoreOnly => '这一面只有分割线。请拍摄有刻印的另一面。';

  @override
  String get faceKindBlank => '这一面没有刻印。请拍摄另一面。';

  @override
  String get exposureLocked => '已按此位置锁定亮度。';

  @override
  String get analyzeStepFindPills => '1/3 正在定位药片…';

  @override
  String get analyzeStepReadImprint => '2/3 正在读取印字…';

  @override
  String get analyzeStepMatchName => '3/3 正在匹配名称…';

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
  String get confirmSelection => '保存参考记录';

  @override
  String get confirmedSaved => '参考记录已保存到本机。';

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
  String get fullFrameHintApi => '照片会原样发送，不会裁剪。';

  @override
  String get statusConfirmed => '已识别';

  @override
  String get statusUnsure => '需选择';

  @override
  String get statusUnknown => '无法识别';

  @override
  String get statusUnknownHint => '可能不在数据库中或照片不清晰。';

  @override
  String pillNumber(int n) {
    return '药片 $n';
  }

  @override
  String get choicesPrompt => '多种药品相似 — 请选择一种：';

  @override
  String get imprintConflictWarning => '刻印与其他信号不一致，请咨询专业人士。';

  @override
  String get durLoadingHint => '正在加载 DUR 安全信息…';

  @override
  String get durSectionTitle => '安全信息 (DUR)';

  @override
  String get durListedFalse => '未登记 DUR 警示，不代表安全。';

  @override
  String durSameIngredientProxy(String name) {
    return '基于相同成分的在售产品($name)。';
  }

  @override
  String get durMfdsOriginal => '药监局原文';

  @override
  String get durIngredientFallback => '该成分';

  @override
  String get durGroupFallback => '相同功效';

  @override
  String get durPlainContraindicationMix => '可能与别的药相互作用，合用前请咨询医生或药师。';

  @override
  String get durPlainPregnancy => '怀孕或可能怀孕者请勿使用。';

  @override
  String get durPlainAge => '某些年龄层不宜使用，请见下方原文。';

  @override
  String durPlainDoseLimit(String ingr) {
    return '$ingr有每日限量，含相同成分的产品同服可能过量。';
  }

  @override
  String get durPlainDuration => '请勿超过规定疗程。';

  @override
  String get durPlainElderly => '老年人需更谨慎使用。';

  @override
  String durPlainDuplicateEffect(String group) {
    return '与具有$group的其他药同服可能效果叠加。';
  }

  @override
  String get durPlainDoNotSplit => '请整粒吞服，勿掰开或咀嚼。';

  @override
  String get durPlainAdditive => '含可能需避开的添加物。';

  @override
  String get durPlainGeneric => '请查看下方官方原文。';

  @override
  String get durInteractionTitle => '配伍禁忌';

  @override
  String durInteractionBody(String a, String b) {
    return '$a与$b不宜同服。';
  }

  @override
  String get durDuplicateTitle => '功效重复';

  @override
  String durDuplicateBody(String group) {
    return '可能功效重叠($group)。';
  }

  @override
  String get durProductInfoTitle => '药品信息';

  @override
  String get durProductName => '产品名';

  @override
  String get durCompany => '企业';

  @override
  String get durOtcType => '类型';

  @override
  String get durDrugClass => '分类';

  @override
  String get durAppearance => '性状';

  @override
  String get durIngredients => '成分';

  @override
  String get durStorage => '贮藏';

  @override
  String get durDocEfficacy => '功效 (PDF)';

  @override
  String get durDocUsage => '用法 (PDF)';

  @override
  String get durDocCaution => '注意 (PDF)';

  @override
  String get durMfdsDetail => '药监局详情';

  @override
  String get linkOpenFailed => '无法打开链接';

  @override
  String get pickFromGallery => '从相册选择';

  @override
  String get chooseAnotherPhoto => '选择另一张照片';

  @override
  String get guideFrameHint => '让药片填满这个框';

  @override
  String get msgConfirmed => '已识别。服用前请咨询药师或医生。';

  @override
  String get msgTied => '这一面有多种药相符。请选择一种，或拍摄同一粒的另一面。';

  @override
  String get msgNotRecognized => '无法识别。可能不在列表中，或照片不清晰。';

  @override
  String msgOutsideCatalog(String text) {
    return '已读到刻印“$text”，但不在参考列表中。不会显示药品名称。';
  }

  @override
  String get msgUnsureRetake => '仅凭这一面无法确定药品名称。请只拍这一粒，靠得更近，并从侧面打光，或拍摄另一面。';

  @override
  String get msgSidesDiffer => '两张照片看起来不是同一粒药。请翻转同一粒再拍。';

  @override
  String get hintSmall => '药片看起来较小。请只拍这一粒，放到画面中央再靠近一些。';

  @override
  String get hintBlur => '照片模糊，请拿稳后重拍。';

  @override
  String get scanOtherSide => '拍摄另一面';

  @override
  String get otherSideTitle => '拍摄同一粒药的另一面';

  @override
  String get otherSideHint => '请翻转同一粒药，不要换成另一粒。';

  @override
  String get takeOtherSidePhoto => '拍摄另一面';

  @override
  String get retryAction => '重试';

  @override
  String get errorTimeout => '服务器响应超时，请检查网络后重试。';

  @override
  String get errorNetwork => '无法连接服务器，请检查网络。';

  @override
  String get errorServer => '服务暂时不可用，请稍后重试。';

  @override
  String get errorOtherSide => '无法比较两面，请重试。';

  @override
  String get errorMissingPillBox => '此结果无法拍摄另一面，请重新分析完整照片。';

  @override
  String get serviceStatus => '识别服务';

  @override
  String get serviceChecking => '正在检查连接…';

  @override
  String get serviceOnline => '在线';

  @override
  String get serviceOffline => '离线 — 识别可能不可用';

  @override
  String get removePhoto => '删除照片';

  @override
  String get errorNoPills => '未找到药片。请靠近一些，用没有花纹的台面，并让每粒药完整可见。';

  @override
  String get saveReferenceTitle => '保存为参考记录？';

  @override
  String saveReferenceSummary(int saved, int skipped) {
    return '将保存 $saved 粒，跳过 $skipped 粒未解决药片。';
  }

  @override
  String get cancelAction => '取消';

  @override
  String get saveReferenceAction => '保存参考记录';

  @override
  String referencesSaved(int count) {
    return '已在本机保存 $count 条参考记录。';
  }

  @override
  String get viewHistory => '查看记录';

  @override
  String get clearHistory => '清空记录';

  @override
  String get clearHistoryTitle => '清空所有参考记录？';

  @override
  String get clearHistoryBody => '本机保存的参考记录将全部删除且无法恢复。';

  @override
  String get deleteHistoryTitle => '删除此参考记录？';

  @override
  String get deleteHistoryBody => '此参考记录将从本机删除。';

  @override
  String get deleteAction => '删除';

  @override
  String get undoAction => '撤销';

  @override
  String get historyDeleted => '参考记录已删除。';

  @override
  String get historyCode => '药品代码';

  @override
  String get historySavedAt => '保存时间';

  @override
  String get historyReferenceNotice => '仅供参考。服用前请让药师或医生确认实物。';

  @override
  String get settingsLanguage => '应用语言';

  @override
  String get settingsLanguageSubtitle => '按钮与界面说明';

  @override
  String get languageSystem => '跟随系统';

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
  String get detectionPreviewTitle => '照片中识别的药片';

  @override
  String get cameraUnavailable => '无法打开相机，请从相册选择照片。';

  @override
  String get shapeRound => '圆形';

  @override
  String get shapeOval => '椭圆形';

  @override
  String get shapeCapsule => '长圆形';

  @override
  String get shapeTriangle => '三角形';

  @override
  String get shapeSquare => '方形';

  @override
  String get shapePentagon => '五边形';

  @override
  String get shapeHexagon => '六边形';

  @override
  String get shapeOctagon => '八边形';

  @override
  String get shapeDiamond => '菱形';

  @override
  String get colorWhite => '白色';

  @override
  String get colorPink => '粉色';

  @override
  String get colorYellow => '黄色';

  @override
  String get colorOrange => '橙色';

  @override
  String get colorLightGreen => '浅绿';

  @override
  String get colorGreen => '绿色';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorPurple => '紫色';

  @override
  String get colorBrown => '棕色';

  @override
  String get colorGray => '灰色';

  @override
  String get colorBlack => '黑色';

  @override
  String get colorRed => '红色';

  @override
  String get analyzingOnServer => '正在服务器分析…';

  @override
  String get analyzeOfflineHint => '未连接服务器，无法分析。请检查 Wi-Fi 或移动数据。';

  @override
  String get galleryFrameHintTitle => '对照引导框';

  @override
  String get galleryFrameHintBody => '与拍摄页的白色框一样，让整颗药片入镜更易识别。如需可重新选图。';

  @override
  String get galleryFrameHintDismiss => '确定';

  @override
  String get firstSaveCoachTitle => '参考记录已保存';

  @override
  String get firstSaveCoachBody => '可在「记录」页查看已保存的药片。服用前请务必让药师或医生核对实物。';

  @override
  String get durTypeContraindication => '配伍禁忌';

  @override
  String get durTypePregnancy => '孕妇·哺乳';

  @override
  String get durTypeAge => '年龄限制';

  @override
  String get durTypeDose => '剂量·用法';

  @override
  String get durTypeDuration => '用药期限';

  @override
  String get durTypeElderly => '老年人注意';

  @override
  String get durTypeDuplicate => '成分重复';

  @override
  String get durTypeDoNotSplit => '不可分割';

  @override
  String get durTypeAdditive => '副作用叠加';

  @override
  String get durTypeGeneric => '注意';

  @override
  String get demoFlowTitle => '30 秒演示流程';

  @override
  String get demoFlowSubtitle => '保存 → 记录 → 详情';

  @override
  String get demoFlowBody =>
      '1. 在拍摄页分析照片，在结果页选择药品并点「保存参考记录」。\n2. 打开「记录」页，点刚保存的条目。\n3. 在详情页查看药品信息与 DUR 摘要。\n\n演示前请确认 Wi-Fi 与服务器在线。';

  @override
  String get nationalListTitle => '由印字找到的候选';

  @override
  String get nationalListBody =>
      '不在照片识别目录（4,519种）中。这是根据官方印字信息找到的候选，并非确定结果。请对照官方照片与实物。';

  @override
  String get choicesPromptSingle => '请确认该候选是否与实物一致。';

  @override
  String get officialPhotoTitle => '官方照片';

  @override
  String get officialPhotoMissing => '无法加载官方照片。';

  @override
  String get sidesUpdated => '已用另一面照片更新这颗药的结果。';

  @override
  String get durTabooTitle => '不宜合用的成分';

  @override
  String get durTabooBody => '来自官方标准，包含本照片中没有的药。这不表示该药安全。';

  @override
  String get yourPhotoLabel => '您的照片';

  @override
  String get predictedDrugLabel => '预测药品（官方）';

  @override
  String get nationalPairExactHint => '正反面印字成对匹配。请与实物及官方照片核对。';

  @override
  String get durUnknownCodesTitle => '无 DUR 信息';

  @override
  String durUnknownCodesBody(String codes) {
    return '以下代码无 DUR 结果：$codes。这不表示药品安全。';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '拍摄';

  @override
  String get captureHint => '让药片在画面中央拍得大一些。';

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
  String get onboardingWelcomeBody =>
      '照片 AI 参考 4,519 种药品。相似时最多显示 8 个候选。结果仅供参考，不是最终结论。需要时由您选择。';

  @override
  String get onboardingCaptureTitle => '拍摄技巧';

  @override
  String get onboardingCaptureTip1 => '靠近，直到药片占满中央框的一半以上。药片本身不要被裁切，只留一点边。';

  @override
  String get onboardingCaptureTip2 => '在药片正上方保持手机水平，让刻印对着镜头。';

  @override
  String get onboardingCaptureTip3 => '用侧面的光，不要用闪光灯。刻印有浅浅的影子时，文字才容易读出。';

  @override
  String get onboardingCaptureTip4 => '用没有花纹的台面。白色药片配深色纸，有颜色的药片配白纸。多粒药请聚在中央。';

  @override
  String get onboardingCaptureTip5 => '每张照片 1~4 粒药更容易读清印字。';

  @override
  String get captureCoachLine =>
      '每张 1~4 粒\n深色无花纹表面 · 正上方水平拍摄\n靠近 · 关闭闪光灯\n光线均匀 · 避免反光和硬阴影';

  @override
  String get onboardingCaptureTip6 => '将手机放在药片正上方并保持水平，避免反光和硬阴影。';

  @override
  String get nationalTwinBody => '有多种药的刻印和外观相同。请从候选中选择，或拍摄另一面。';

  @override
  String get appearanceClippedHint => '照片过亮，颜色发白。请关闭闪光灯后重拍。';

  @override
  String get appearanceUnreliableHint => '颜色和大小测量不确定。颜色相近只作参考。';

  @override
  String get faceKindLogo => '这一面是商标。请拍摄有刻印的另一面。';

  @override
  String get faceKindScoreOnly => '这一面只有分割线。请拍摄有刻印的另一面。';

  @override
  String get faceKindBlank => '这一面没有刻印。请拍摄另一面。';

  @override
  String get exposureLocked => '已按此位置锁定亮度。';

  @override
  String get analyzeStepFindPills => '1/3 正在定位药片…';

  @override
  String get analyzeStepReadImprint => '2/3 正在读取印字…';

  @override
  String get analyzeStepMatchName => '3/3 正在匹配名称…';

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
  String get confirmSelection => '保存参考记录';

  @override
  String get confirmedSaved => '参考记录已保存到本机。';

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
  String get fullFrameHintApi => '照片会原样发送，不会裁剪。';

  @override
  String get statusConfirmed => '已识别';

  @override
  String get statusUnsure => '需选择';

  @override
  String get statusUnknown => '无法识别';

  @override
  String get statusUnknownHint => '可能不在数据库中或照片不清晰。';

  @override
  String pillNumber(int n) {
    return '药片 $n';
  }

  @override
  String get choicesPrompt => '多种药品相似 — 请选择一种：';

  @override
  String get imprintConflictWarning => '刻印与其他信号不一致，请咨询专业人士。';

  @override
  String get durLoadingHint => '正在加载 DUR 安全信息…';

  @override
  String get durSectionTitle => '安全信息 (DUR)';

  @override
  String get durListedFalse => '未登记 DUR 警示，不代表安全。';

  @override
  String durSameIngredientProxy(String name) {
    return '基于相同成分的在售产品($name)。';
  }

  @override
  String get durMfdsOriginal => '药监局原文';

  @override
  String get durIngredientFallback => '该成分';

  @override
  String get durGroupFallback => '相同功效';

  @override
  String get durPlainContraindicationMix => '可能与别的药相互作用，合用前请咨询医生或药师。';

  @override
  String get durPlainPregnancy => '怀孕或可能怀孕者请勿使用。';

  @override
  String get durPlainAge => '某些年龄层不宜使用，请见下方原文。';

  @override
  String durPlainDoseLimit(String ingr) {
    return '$ingr有每日限量，含相同成分的产品同服可能过量。';
  }

  @override
  String get durPlainDuration => '请勿超过规定疗程。';

  @override
  String get durPlainElderly => '老年人需更谨慎使用。';

  @override
  String durPlainDuplicateEffect(String group) {
    return '与具有$group的其他药同服可能效果叠加。';
  }

  @override
  String get durPlainDoNotSplit => '请整粒吞服，勿掰开或咀嚼。';

  @override
  String get durPlainAdditive => '含可能需避开的添加物。';

  @override
  String get durPlainGeneric => '请查看下方官方原文。';

  @override
  String get durInteractionTitle => '配伍禁忌';

  @override
  String durInteractionBody(String a, String b) {
    return '$a与$b不宜同服。';
  }

  @override
  String get durDuplicateTitle => '功效重复';

  @override
  String durDuplicateBody(String group) {
    return '可能功效重叠($group)。';
  }

  @override
  String get durProductInfoTitle => '药品信息';

  @override
  String get durProductName => '产品名';

  @override
  String get durCompany => '企业';

  @override
  String get durOtcType => '类型';

  @override
  String get durDrugClass => '分类';

  @override
  String get durAppearance => '性状';

  @override
  String get durIngredients => '成分';

  @override
  String get durStorage => '贮藏';

  @override
  String get durDocEfficacy => '功效 (PDF)';

  @override
  String get durDocUsage => '用法 (PDF)';

  @override
  String get durDocCaution => '注意 (PDF)';

  @override
  String get durMfdsDetail => '药监局详情';

  @override
  String get linkOpenFailed => '无法打开链接';

  @override
  String get pickFromGallery => '从相册选择';

  @override
  String get chooseAnotherPhoto => '选择另一张照片';

  @override
  String get guideFrameHint => '让药片填满这个框';

  @override
  String get msgConfirmed => '已识别。服用前请咨询药师或医生。';

  @override
  String get msgTied => '这一面有多种药相符。请选择一种，或拍摄同一粒的另一面。';

  @override
  String get msgNotRecognized => '无法识别。可能不在列表中，或照片不清晰。';

  @override
  String msgOutsideCatalog(String text) {
    return '已读到刻印“$text”，但不在参考列表中。不会显示药品名称。';
  }

  @override
  String get msgUnsureRetake => '仅凭这一面无法确定药品名称。请只拍这一粒，靠得更近，并从侧面打光，或拍摄另一面。';

  @override
  String get msgSidesDiffer => '两张照片看起来不是同一粒药。请翻转同一粒再拍。';

  @override
  String get hintSmall => '药片看起来较小。请只拍这一粒，放到画面中央再靠近一些。';

  @override
  String get hintBlur => '照片模糊，请拿稳后重拍。';

  @override
  String get scanOtherSide => '拍摄另一面';

  @override
  String get otherSideTitle => '拍摄同一粒药的另一面';

  @override
  String get otherSideHint => '请翻转同一粒药，不要换成另一粒。';

  @override
  String get takeOtherSidePhoto => '拍摄另一面';

  @override
  String get retryAction => '重试';

  @override
  String get errorTimeout => '服务器响应超时，请检查网络后重试。';

  @override
  String get errorNetwork => '无法连接服务器，请检查网络。';

  @override
  String get errorServer => '服务暂时不可用，请稍后重试。';

  @override
  String get errorOtherSide => '无法比较两面，请重试。';

  @override
  String get errorMissingPillBox => '此结果无法拍摄另一面，请重新分析完整照片。';

  @override
  String get serviceStatus => '识别服务';

  @override
  String get serviceChecking => '正在检查连接…';

  @override
  String get serviceOnline => '在线';

  @override
  String get serviceOffline => '离线 — 识别可能不可用';

  @override
  String get removePhoto => '删除照片';

  @override
  String get errorNoPills => '未找到药片。请靠近一些，用没有花纹的台面，并让每粒药完整可见。';

  @override
  String get saveReferenceTitle => '保存为参考记录？';

  @override
  String saveReferenceSummary(int saved, int skipped) {
    return '将保存 $saved 粒，跳过 $skipped 粒未解决药片。';
  }

  @override
  String get cancelAction => '取消';

  @override
  String get saveReferenceAction => '保存参考记录';

  @override
  String referencesSaved(int count) {
    return '已在本机保存 $count 条参考记录。';
  }

  @override
  String get viewHistory => '查看记录';

  @override
  String get clearHistory => '清空记录';

  @override
  String get clearHistoryTitle => '清空所有参考记录？';

  @override
  String get clearHistoryBody => '本机保存的参考记录将全部删除且无法恢复。';

  @override
  String get deleteHistoryTitle => '删除此参考记录？';

  @override
  String get deleteHistoryBody => '此参考记录将从本机删除。';

  @override
  String get deleteAction => '删除';

  @override
  String get undoAction => '撤销';

  @override
  String get historyDeleted => '参考记录已删除。';

  @override
  String get historyCode => '药品代码';

  @override
  String get historySavedAt => '保存时间';

  @override
  String get historyReferenceNotice => '仅供参考。服用前请让药师或医生确认实物。';

  @override
  String get settingsLanguage => '应用语言';

  @override
  String get settingsLanguageSubtitle => '按钮与界面说明';

  @override
  String get languageSystem => '跟随系统';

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
  String get detectionPreviewTitle => '照片中识别的药片';

  @override
  String get cameraUnavailable => '无法打开相机，请从相册选择照片。';

  @override
  String get shapeRound => '圆形';

  @override
  String get shapeOval => '椭圆形';

  @override
  String get shapeCapsule => '长圆形';

  @override
  String get shapeTriangle => '三角形';

  @override
  String get shapeSquare => '方形';

  @override
  String get shapePentagon => '五边形';

  @override
  String get shapeHexagon => '六边形';

  @override
  String get shapeOctagon => '八边形';

  @override
  String get shapeDiamond => '菱形';

  @override
  String get colorWhite => '白色';

  @override
  String get colorPink => '粉色';

  @override
  String get colorYellow => '黄色';

  @override
  String get colorOrange => '橙色';

  @override
  String get colorLightGreen => '浅绿';

  @override
  String get colorGreen => '绿色';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorPurple => '紫色';

  @override
  String get colorBrown => '棕色';

  @override
  String get colorGray => '灰色';

  @override
  String get colorBlack => '黑色';

  @override
  String get colorRed => '红色';

  @override
  String get analyzingOnServer => '正在服务器分析…';

  @override
  String get analyzeOfflineHint => '未连接服务器，无法分析。请检查 Wi-Fi 或移动数据。';

  @override
  String get galleryFrameHintTitle => '对照引导框';

  @override
  String get galleryFrameHintBody => '与拍摄页的白色框一样，让整颗药片入镜更易识别。如需可重新选图。';

  @override
  String get galleryFrameHintDismiss => '确定';

  @override
  String get firstSaveCoachTitle => '参考记录已保存';

  @override
  String get firstSaveCoachBody => '可在「记录」页查看已保存的药片。服用前请务必让药师或医生核对实物。';

  @override
  String get durTypeContraindication => '配伍禁忌';

  @override
  String get durTypePregnancy => '孕妇·哺乳';

  @override
  String get durTypeAge => '年龄限制';

  @override
  String get durTypeDose => '剂量·用法';

  @override
  String get durTypeDuration => '用药期限';

  @override
  String get durTypeElderly => '老年人注意';

  @override
  String get durTypeDuplicate => '成分重复';

  @override
  String get durTypeDoNotSplit => '不可分割';

  @override
  String get durTypeAdditive => '副作用叠加';

  @override
  String get durTypeGeneric => '注意';

  @override
  String get demoFlowTitle => '30 秒演示流程';

  @override
  String get demoFlowSubtitle => '保存 → 记录 → 详情';

  @override
  String get demoFlowBody =>
      '1. 在拍摄页分析照片，在结果页选择药品并点「保存参考记录」。\n2. 打开「记录」页，点刚保存的条目。\n3. 在详情页查看药品信息与 DUR 摘要。\n\n演示前请确认 Wi-Fi 与服务器在线。';

  @override
  String get nationalListTitle => '由印字找到的候选';

  @override
  String get nationalListBody =>
      '不在照片识别目录（4,519种）中。这是根据官方印字信息找到的候选，并非确定结果。请对照官方照片与实物。';

  @override
  String get choicesPromptSingle => '请确认该候选是否与实物一致。';

  @override
  String get officialPhotoTitle => '官方照片';

  @override
  String get officialPhotoMissing => '无法加载官方照片。';

  @override
  String get sidesUpdated => '已用另一面照片更新这颗药的结果。';

  @override
  String get durTabooTitle => '不宜合用的成分';

  @override
  String get durTabooBody => '来自官方标准，包含本照片中没有的药。这不表示该药安全。';

  @override
  String get yourPhotoLabel => '您的照片';

  @override
  String get predictedDrugLabel => '预测药品（官方）';

  @override
  String get nationalPairExactHint => '正反面印字成对匹配。请与实物及官方照片核对。';

  @override
  String get durUnknownCodesTitle => '无 DUR 信息';

  @override
  String durUnknownCodesBody(String codes) {
    return '以下代码无 DUR 结果：$codes。这不表示药品安全。';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'PillCheck';

  @override
  String get captureTitle => '拍攝';

  @override
  String get captureHint => '讓藥片在畫面中央拍得大一些。';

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
  String get onboardingWelcomeBody =>
      '照片 AI 參考 4,519 種藥品。相似時最多顯示 8 個候選。結果僅供參考，不是最終結論。需要時由您選擇。';

  @override
  String get onboardingCaptureTitle => '拍攝技巧';

  @override
  String get onboardingCaptureTip1 => '靠近，直到藥片占滿中央框的一半以上。藥片本身不要被裁切，只留一點邊。';

  @override
  String get onboardingCaptureTip2 => '在藥片正上方保持手機水平，讓刻印對著鏡頭。';

  @override
  String get onboardingCaptureTip3 => '用側面的光，不要用閃光燈。刻印有淺淺的影子時，文字才容易讀出。';

  @override
  String get onboardingCaptureTip4 => '用沒有花紋的台面。白色藥片配深色紙，有顏色的藥片配白紙。多粒藥請聚在中央。';

  @override
  String get onboardingCaptureTip5 => '每張照片 1~4 粒藥更容易讀清印字。';

  @override
  String get captureCoachLine =>
      '每張 1~4 粒\n深色無花紋表面 · 正上方水平拍攝\n靠近 · 關閉閃光燈\n光線均勻 · 避免反光和硬陰影';

  @override
  String get onboardingCaptureTip6 => '將手機放在藥片正上方並保持水平，避免反光和硬陰影。';

  @override
  String get nationalTwinBody => '有多種藥的刻印和外觀相同。請從候選中選擇，或拍攝另一面。';

  @override
  String get appearanceClippedHint => '照片過亮，顏色發白。請關閉閃光燈後重拍。';

  @override
  String get appearanceUnreliableHint => '顏色和大小測量不確定。顏色相近只作參考。';

  @override
  String get faceKindLogo => '這一面是商標。請拍攝有刻印的另一面。';

  @override
  String get faceKindScoreOnly => '這一面只有分割線。請拍攝有刻印的另一面。';

  @override
  String get faceKindBlank => '這一面沒有刻印。請拍攝另一面。';

  @override
  String get exposureLocked => '已按此位置鎖定亮度。';

  @override
  String get analyzeStepFindPills => '1/3 正在定位藥片…';

  @override
  String get analyzeStepReadImprint => '2/3 正在讀取印字…';

  @override
  String get analyzeStepMatchName => '3/3 正在匹配名稱…';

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
  String get confirmSelection => '儲存參考紀錄';

  @override
  String get confirmedSaved => '參考紀錄已儲存到本機。';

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
  String get fullFrameHintApi => '照片會原樣傳送，不會裁剪。';

  @override
  String get statusConfirmed => '已識別';

  @override
  String get statusUnsure => '需選擇';

  @override
  String get statusUnknown => '無法識別';

  @override
  String get statusUnknownHint => '可能不在資料庫中或照片不清晰。';

  @override
  String pillNumber(int n) {
    return '藥片 $n';
  }

  @override
  String get choicesPrompt => '多種藥品相似 — 請選擇一種：';

  @override
  String get imprintConflictWarning => '刻印與其他訊號不一致，請諮詢專業人士。';

  @override
  String get durLoadingHint => '正在載入 DUR 安全資訊…';

  @override
  String get durSectionTitle => '安全資訊 (DUR)';

  @override
  String get durListedFalse => '未登記 DUR 警示，不代表安全。';

  @override
  String durSameIngredientProxy(String name) {
    return '基於相同成分的在售產品($name)。';
  }

  @override
  String get durMfdsOriginal => '食藥署原文';

  @override
  String get durIngredientFallback => '該成分';

  @override
  String get durGroupFallback => '相同功效';

  @override
  String get durPlainContraindicationMix => '可能與別的藥相互作用，合用前請諮詢醫師或藥師。';

  @override
  String get durPlainPregnancy => '懷孕或可能懷孕者請勿使用。';

  @override
  String get durPlainAge => '某些年齡層不宜使用，請見下方原文。';

  @override
  String durPlainDoseLimit(String ingr) {
    return '$ingr有每日限量，含相同成分的產品同服可能過量。';
  }

  @override
  String get durPlainDuration => '請勿超過規定療程。';

  @override
  String get durPlainElderly => '老年人需更謹慎使用。';

  @override
  String durPlainDuplicateEffect(String group) {
    return '與具有$group的其他藥同服可能效果疊加。';
  }

  @override
  String get durPlainDoNotSplit => '請整粒吞服，勿掰開或咀嚼。';

  @override
  String get durPlainAdditive => '含可能需避開的添加物。';

  @override
  String get durPlainGeneric => '請查看下方官方原文。';

  @override
  String get durInteractionTitle => '配伍禁忌';

  @override
  String durInteractionBody(String a, String b) {
    return '$a與$b不宜同服。';
  }

  @override
  String get durDuplicateTitle => '功效重複';

  @override
  String durDuplicateBody(String group) {
    return '可能功效重疊($group)。';
  }

  @override
  String get durProductInfoTitle => '藥品資訊';

  @override
  String get durProductName => '產品名';

  @override
  String get durCompany => '企業';

  @override
  String get durOtcType => '類型';

  @override
  String get durDrugClass => '分類';

  @override
  String get durAppearance => '性狀';

  @override
  String get durIngredients => '成分';

  @override
  String get durStorage => '貯藏';

  @override
  String get durDocEfficacy => '功效 (PDF)';

  @override
  String get durDocUsage => '用法 (PDF)';

  @override
  String get durDocCaution => '注意 (PDF)';

  @override
  String get durMfdsDetail => '食藥署詳情';

  @override
  String get linkOpenFailed => '無法開啟連結';

  @override
  String get pickFromGallery => '從相簿選擇';

  @override
  String get chooseAnotherPhoto => '選擇另一張照片';

  @override
  String get guideFrameHint => '讓藥片填滿這個框';

  @override
  String get msgConfirmed => '已識別。服用前請諮詢藥師或醫師。';

  @override
  String get msgTied => '這一面有多種藥相符。請選擇一種，或拍攝同一粒的另一面。';

  @override
  String get msgNotRecognized => '無法識別。可能不在清單中，或照片不清晰。';

  @override
  String msgOutsideCatalog(String text) {
    return '已讀到刻印「$text」，但不在參考清單中。不會顯示藥品名稱。';
  }

  @override
  String get msgUnsureRetake => '僅憑這一面無法確定藥品名稱。請只拍這一粒，靠得更近，並從側面打光，或拍攝另一面。';

  @override
  String get msgSidesDiffer => '兩張照片看起來不是同一粒藥。請翻轉同一粒再拍。';

  @override
  String get hintSmall => '藥片看起來較小。請只拍這一粒，放到畫面中央再靠近一些。';

  @override
  String get hintBlur => '照片模糊，請拿穩後重拍。';

  @override
  String get scanOtherSide => '拍攝另一面';

  @override
  String get otherSideTitle => '拍攝同一粒藥的另一面';

  @override
  String get otherSideHint => '請翻轉同一粒藥，不要換成另一粒。';

  @override
  String get takeOtherSidePhoto => '拍攝另一面';

  @override
  String get retryAction => '重試';

  @override
  String get errorTimeout => '伺服器回應逾時，請檢查網路後重試。';

  @override
  String get errorNetwork => '無法連線伺服器，請檢查網路。';

  @override
  String get errorServer => '服務暫時無法使用，請稍後重試。';

  @override
  String get errorOtherSide => '無法比較兩面，請重試。';

  @override
  String get errorMissingPillBox => '此結果無法拍攝另一面，請重新分析完整照片。';

  @override
  String get serviceStatus => '識別服務';

  @override
  String get serviceChecking => '正在檢查連線…';

  @override
  String get serviceOnline => '已連線';

  @override
  String get serviceOffline => '離線 — 識別可能無法使用';

  @override
  String get removePhoto => '刪除照片';

  @override
  String get errorNoPills => '未找到藥片。請靠近一些，用沒有花紋的台面，並讓每粒藥完整可見。';

  @override
  String get saveReferenceTitle => '儲存為參考紀錄？';

  @override
  String saveReferenceSummary(int saved, int skipped) {
    return '將儲存 $saved 粒，略過 $skipped 粒未解決藥片。';
  }

  @override
  String get cancelAction => '取消';

  @override
  String get saveReferenceAction => '儲存參考紀錄';

  @override
  String referencesSaved(int count) {
    return '已在本機儲存 $count 筆參考紀錄。';
  }

  @override
  String get viewHistory => '查看紀錄';

  @override
  String get clearHistory => '清除紀錄';

  @override
  String get clearHistoryTitle => '清除所有參考紀錄？';

  @override
  String get clearHistoryBody => '本機儲存的參考紀錄將全部刪除且無法復原。';

  @override
  String get deleteHistoryTitle => '刪除此參考紀錄？';

  @override
  String get deleteHistoryBody => '此參考紀錄將從本機刪除。';

  @override
  String get deleteAction => '刪除';

  @override
  String get undoAction => '復原';

  @override
  String get historyDeleted => '參考紀錄已刪除。';

  @override
  String get historyCode => '藥品代碼';

  @override
  String get historySavedAt => '儲存時間';

  @override
  String get historyReferenceNotice => '僅供參考。服用前請讓藥師或醫師確認實物。';

  @override
  String get settingsLanguage => '應用語言';

  @override
  String get settingsLanguageSubtitle => '按鈕與介面說明';

  @override
  String get languageSystem => '跟隨系統';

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
  String get detectionPreviewTitle => '照片中識別的藥片';

  @override
  String get cameraUnavailable => '無法開啟相機，請從相簿選擇照片。';

  @override
  String get shapeRound => '圓形';

  @override
  String get shapeOval => '橢圓形';

  @override
  String get shapeCapsule => '長圓形';

  @override
  String get shapeTriangle => '三角形';

  @override
  String get shapeSquare => '方形';

  @override
  String get shapePentagon => '五邊形';

  @override
  String get shapeHexagon => '六邊形';

  @override
  String get shapeOctagon => '八邊形';

  @override
  String get shapeDiamond => '菱形';

  @override
  String get colorWhite => '白色';

  @override
  String get colorPink => '粉色';

  @override
  String get colorYellow => '黃色';

  @override
  String get colorOrange => '橙色';

  @override
  String get colorLightGreen => '淺綠';

  @override
  String get colorGreen => '綠色';

  @override
  String get colorBlue => '藍色';

  @override
  String get colorPurple => '紫色';

  @override
  String get colorBrown => '棕色';

  @override
  String get colorGray => '灰色';

  @override
  String get colorBlack => '黑色';

  @override
  String get colorRed => '紅色';

  @override
  String get analyzingOnServer => '正在伺服器分析…';

  @override
  String get analyzeOfflineHint => '未連線伺服器，無法分析。請檢查 Wi-Fi 或行動數據。';

  @override
  String get galleryFrameHintTitle => '對照引導框';

  @override
  String get galleryFrameHintBody => '與拍攝頁的白色框一樣，讓整顆藥片入鏡更易識別。如需可重新選圖。';

  @override
  String get galleryFrameHintDismiss => '確定';

  @override
  String get firstSaveCoachTitle => '參考記錄已儲存';

  @override
  String get firstSaveCoachBody => '可在「記錄」頁查看已儲存的藥片。服用前請務必讓藥師或醫師核對實物。';

  @override
  String get durTypeContraindication => '配伍禁忌';

  @override
  String get durTypePregnancy => '孕婦·哺乳';

  @override
  String get durTypeAge => '年齡限制';

  @override
  String get durTypeDose => '劑量·用法';

  @override
  String get durTypeDuration => '用藥期限';

  @override
  String get durTypeElderly => '老年人注意';

  @override
  String get durTypeDuplicate => '成分重複';

  @override
  String get durTypeDoNotSplit => '不可分割';

  @override
  String get durTypeAdditive => '副作用疊加';

  @override
  String get durTypeGeneric => '注意';

  @override
  String get demoFlowTitle => '30 秒示範流程';

  @override
  String get demoFlowSubtitle => '儲存 → 記錄 → 詳情';

  @override
  String get demoFlowBody =>
      '1. 在拍攝頁分析照片，在結果頁選擇藥品並點「儲存參考記錄」。\n2. 開啟「記錄」頁，點剛儲存的項目。\n3. 在詳情頁查看藥品資訊與 DUR 摘要。\n\n示範前請確認 Wi-Fi 與伺服器在線。';

  @override
  String get nationalListTitle => '由印字找到的候選';

  @override
  String get nationalListBody =>
      '不在照片識別目錄（4,519種）中。這是根據官方印字資訊找到的候選，並非確定結果。請對照官方照片與實物。';

  @override
  String get choicesPromptSingle => '請確認該候選是否與實物一致。';

  @override
  String get officialPhotoTitle => '官方照片';

  @override
  String get officialPhotoMissing => '無法載入官方照片。';

  @override
  String get sidesUpdated => '已用另一面照片更新這顆藥的結果。';

  @override
  String get durTabooTitle => '不宜合用的成分';

  @override
  String get durTabooBody => '來自官方標準，包含本照片中沒有的藥。這不表示該藥安全。';

  @override
  String get yourPhotoLabel => '您的照片';

  @override
  String get predictedDrugLabel => '預測藥品（官方）';

  @override
  String get nationalPairExactHint => '正反面印字成對匹配。請與實物及官方照片核對。';

  @override
  String get durUnknownCodesTitle => '無 DUR 資訊';

  @override
  String durUnknownCodesBody(String codes) {
    return '以下代碼無 DUR 結果：$codes。這不表示藥品安全。';
  }
}
