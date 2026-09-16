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
  String get historyTitle => '记录';

  @override
  String get historyEmpty => '暂无扫描记录。';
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
  String get historyTitle => '记录';

  @override
  String get historyEmpty => '暂无扫描记录。';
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
  String get historyTitle => '紀錄';

  @override
  String get historyEmpty => '尚無掃描紀錄。';
}
