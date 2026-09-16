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
  String get historyTitle => '履歴';

  @override
  String get historyEmpty => 'スキャン履歴はありません。';
}
