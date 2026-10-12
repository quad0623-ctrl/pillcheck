import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:pillcheck/flow/flow_strings_cjk.dart';
import 'package:pillcheck/flow/flow_strings_ko_en.dart';

/// `t()` of `/ui`: the page's text in the app language, English when a key is missing.
class FlowText {
  FlowText._(this.lang, this._table);

  factory FlowText.of(BuildContext context) =>
      FlowText.forLocale(Localizations.localeOf(context));

  factory FlowText.forLocale(Locale locale) {
    final lang = langFor(locale);
    final table = flowStringsKoEn[lang] ?? flowStringsCjk[lang] ?? _en;
    return FlowText._(lang, table);
  }

  static Map<String, Object> get _en => flowStringsKoEn['en']!;

  /// ko, en, ja, zh_Hans or zh_Hant.
  static String langFor(Locale locale) {
    switch (locale.languageCode) {
      case 'ko':
        return 'ko';
      case 'ja':
        return 'ja';
      case 'zh':
        return locale.scriptCode == 'Hant' ||
                const {'TW', 'HK', 'MO'}.contains(locale.countryCode)
            ? 'zh_Hant'
            : 'zh_Hans';
      default:
        return 'en';
    }
  }

  final String lang;
  final Map<String, Object> _table;

  bool get isEnglish => lang == 'en';

  String call(String key, [Map<String, Object?>? params]) {
    final s = _table[key] ?? _en[key];
    var out = s is String ? s : key;
    if (params != null) {
      for (final e in params.entries) {
        out = out.split('{${e.key}}').join('${e.value ?? ''}');
      }
    }
    return out;
  }

  /// `tMap()`: a server word (colour, shape, voter, face) in the app language, else as sent.
  String map(String table, Object? value) {
    final v = '$value';
    final m = _table[table] ?? _en[table];
    if (m is Map && m[v] is String) return m[v] as String;
    return v;
  }

  /// Fixed plain-language line for one DUR type, or null.
  String? plain(String? type) {
    final m = _table['plain'];
    if (type == null || m is! Map) return null;
    final s = m[type];
    return s is String ? s : null;
  }
}

/// The `/ui` strings carry a little markup (`<b>`, `<br>`). Bold runs become TextSpans.
List<InlineSpan> markupSpans(String text, {TextStyle? bold}) {
  final spans = <InlineSpan>[];
  final re = RegExp(r'<b>(.*?)</b>|<br\s*/?>', dotAll: true);
  var at = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
    if (m.group(0)!.startsWith('<br')) {
      spans.add(const TextSpan(text: '\n'));
    } else {
      spans.add(TextSpan(
        text: m.group(1),
        style: bold ?? const TextStyle(fontWeight: FontWeight.w700),
      ));
    }
    at = m.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}

class MarkupText extends StatelessWidget {
  const MarkupText(this.text, {super.key, this.style, this.bold, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextStyle? bold;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(style: style, children: markupSpans(text, bold: bold)),
      textAlign: textAlign,
    );
  }
}
