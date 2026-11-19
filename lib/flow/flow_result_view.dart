import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pillcheck/flow/flow_controller.dart';
import 'package:pillcheck/flow/flow_data.dart';
import 'package:pillcheck/flow/flow_painters.dart';
import 'package:pillcheck/flow/flow_style.dart';
import 'package:pillcheck/flow/flow_text.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

typedef _S = FlowStyle;

/// #result-view of `/ui`: the photo with its boxes, the summary, DUR banners and one card per pill.
class FlowResultView extends StatelessWidget {
  const FlowResultView({super.key, required this.controller, required this.result});

  final FlowController controller;
  final FlowResult result;

  @override
  Widget build(BuildContext context) {
    final t = FlowText.of(context);
    final l10n = AppLocalizations.of(context)!;
    final data = result.data;
    final pills = result.pills;
    final pad = MediaQuery.paddingOf(context);
    final n = toInt(data['n_pills'], pills.length);
    final counts = {'confirmed': 0, 'unsure': 0, 'unknown': 0};
    for (final p in pills) {
      counts[statusOf(p)] = counts[statusOf(p)]! + 1;
    }
    final det = asMap(data['detector']);
    final total = asMap(data['timings_ms'])['total'];
    final weak = asList(data['weak_boxes']).length;
    final cut = det['max_reached'] == true ? asList(det['skipped_boxes']).length : 0;
    final ms = isNum(total) ? ' <m>(${(total as num).round()} ms)</m>' : '';
    final summary = result.sides
        ? t('s_sides') + ms
        : n > 0
            ? t('s_found', {'n': n, 'c': counts['confirmed'], 'u': counts['unsure'], 'k': counts['unknown']}) +
                (cut > 0 ? t('s_cut', {'n': n + cut, 'k': n}) : '') +
                (weak > 0 ? t('s_weak', {'n': weak}) : '') +
                ms
            : '${t('s_none')} <m>${t('s_peak', {'p': fixed(det['peak_max'] ?? 0, 2), 't': fixed(det['thresh_low'] ?? 0, 2)})}</m>';
    final canSave = !result.historySaved && controller.historyEntries(result).isNotEmpty;

    return ColoredBox(
      color: _S.page,
      child: ListView(
        key: ValueKey(controller.resultGeneration),
        padding: EdgeInsets.fromLTRB(
          16,
          math.max(20, pad.top),
          16,
          math.max(32, pad.bottom),
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PhotoWrap(result: result, backLabel: t('c_back'), side1: t('c_side1'), side2: t('c_side2'), semantics: result.sides ? t('a_sides') : t('a_photo', {'n': n})),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        _Legend(flowStatusColors['confirmed']!, t('lg_identified')),
                        _Legend(flowStatusColors['unsure']!, t('lg_possible')),
                        _Legend(flowStatusColors['unknown']!, t('lg_unknown')),
                        _Legend(flowGray, t('lg_dashed')),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 4, 2, 14),
                    child: _SummaryText(summary),
                  ),
                  for (final a in controller.durAlerts) _DurAlertBox(alert: a, t: t),
                  for (var i = 0; i < pills.length; i++)
                    _PillCard(controller: controller, result: result, index: i, t: t),
                  if (result.sides && controller.last != null)
                    FlowButton.secondary(
                      label: t('back_full'),
                      onPressed: controller.backToFull,
                      color: _S.teal,
                      border: _S.teal,
                    ),
                  FlowButton.primary(label: t('scan_another'), onPressed: controller.takePhoto),
                  if (canSave || result.historySaved)
                    FlowButton.secondary(
                      label: l10n.saveReferenceAction,
                      color: _S.teal,
                      border: _S.teal,
                      onPressed: canSave
                          ? () async {
                              final messenger = ScaffoldMessenger.maybeOf(context);
                              final count = await controller.saveToHistory(result);
                              messenger?.showSnackBar(
                                SnackBar(content: Text(l10n.referencesSaved(count))),
                              );
                            }
                          : null,
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      l10n.disclaimer,
                      textAlign: TextAlign.center,
                      style: _S.style(size: 12, color: _S.gray, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The summary line: `<b>` bold, `<m>` the muted timing / detector part.
class _SummaryText extends StatelessWidget {
  const _SummaryText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final re = RegExp(r'<m>(.*?)</m>', dotAll: true);
    var at = 0;
    for (final m in re.allMatches(text)) {
      spans.addAll(markupSpans(text.substring(at, m.start), bold: _bold));
      spans.add(TextSpan(text: m.group(1), style: _S.style(color: _S.gray)));
      at = m.end;
    }
    spans.addAll(markupSpans(text.substring(at), bold: _bold));
    return Text.rich(
      TextSpan(style: _S.style(size: 14, color: _S.gray600, height: 1.5), children: spans),
    );
  }

  static final _bold = _S.style(size: 14, weight: FontWeight.w700, color: _S.text, height: 1.5);
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(right: 5),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        Text(label, style: _S.style(size: 12, color: _S.gray)),
      ],
    );
  }
}

class _PhotoWrap extends StatelessWidget {
  const _PhotoWrap({
    required this.result,
    required this.backLabel,
    required this.side1,
    required this.side2,
    required this.semantics,
  });

  final FlowResult result;
  final String backLabel;
  final String side1;
  final String side2;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final front = result.front;
    final backBox = result.pills.isNotEmpty ? boxOf(result.pills.first['box']) : null;
    final Widget picture;
    if (result.sides && front != null && backBox != null) {
      picture = AspectRatio(
        aspectRatio: SidesPainter.width / SidesPainter.height,
        child: CustomPaint(
          painter: SidesPainter(front: front, back: result.photo, backBox: backBox, label1: side1, label2: side2),
        ),
      );
    } else {
      picture = AspectRatio(
        aspectRatio: result.photo.width / result.photo.height,
        child: CustomPaint(
          painter: DetectionsPainter(photo: result.photo, result: result, backLabel: backLabel),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 32, offset: Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(label: semantics, image: true, child: picture),
    );
  }
}

// ---------------------------------------------------------------------------------------------
// one pill

class _PillCard extends StatelessWidget {
  const _PillCard({
    required this.controller,
    required this.result,
    required this.index,
    required this.t,
  });

  final FlowController controller;
  final FlowResult result;
  final int index;
  final FlowText t;

  String _face(Object? f) => f == null || '$f'.isEmpty ? '?' : t.map('face', f);

  String _voter(Object? v) {
    final parts = '$v'.split('@');
    return t.map('voter', parts[0]) + (parts.length > 1 ? ' ${t('side_sfx', {'n': parts[1]})}' : '');
  }

  @override
  Widget build(BuildContext context) {
    final i = index;
    final p = result.pills[i];
    final st = statusOf(p);
    final d = asMap(p['drug']);
    final hasDrug = d.isNotEmpty;
    final tied = strings(p['tied']);
    final cands = maps(p['candidates']);
    final tiedNames = cands.where((c) => tied.contains(c['code'])).toList();
    final sides = result.sides;

    // title
    final List<Widget> title;
    if (hasDrug && tied.isEmpty) {
      title = [
        Text(str(d['name_ko']).isNotEmpty ? str(d['name_ko']) : str(d['code']), style: _nameKo),
        if (str(d['name_en']).isNotEmpty) Text(str(d['name_en']), style: _nameEn),
      ];
    } else if (tied.isNotEmpty) {
      title = [Text(t('n_possible', {'n': tiedNames.length}), style: _nameKo)];
    } else {
      title = [Text(t('not_recognised'), style: _nameKo)];
    }

    // reads
    final im = asMap(p['imprint']);
    final InlineSpan imprintVal = str(im['text']).isNotEmpty
        ? TextSpan(children: [
            TextSpan(text: str(im['text'])),
            TextSpan(
              text: ' (${t('reads', {'s': toInt(im['support']), 'n': toInt(im['of'])})}${im['used'] == true ? '' : ', ${t('not_used')}'})',
              style: _mutedValue,
            ),
          ])
        : TextSpan(text: isNum(im['blank_support']) && (im['blank_support'] as num) >= 6 ? t('blank_face') : '—');
    final voters = hasDrug
        ? (cands.isNotEmpty ? strings(cands.first['voters']).map(_voter).join(', ') : '').ifEmpty(t('none'))
        : '—';
    final oc = asMap(p['ocr']);
    final InlineSpan ocrVal = oc['skipped'] == true
        ? TextSpan(text: t('ocr_skipped'), style: _mutedValue)
        : str(oc['text']).isNotEmpty
            ? TextSpan(children: [
                TextSpan(text: str(oc['text'])),
                TextSpan(
                  text: ' (${str(oc['match']).isNotEmpty ? str(oc['match']) : t('no_match')}${oc['votes'] == true ? '' : ', ${t('not_used')}'})',
                  style: _mutedValue,
                ),
              ])
            : const TextSpan(text: '—');
    final ap = asMap(asMap(p['appearance'])['measured']);
    final apVal = ap.isNotEmpty ? '${t.map('col', ap['colour'])}, ${t.map('shp', ap['shape'])}' : '—';

    // choices: the server's order, not the candidates'
    final byCode = <String, Map<String, dynamic>>{};
    for (final c in cands) {
      byCode.putIfAbsent(str(c['code']), () => c);
    }
    final choices = strings(p['choices']).map((code) => byCode[code] ?? {'code': code}).toList();
    final chosen = result.chosen[i];
    final canFlip = !sides && p['status'] != 'confirmed';

    final debug = asMap(p['debug']);
    final hints = strings(p['quality_hint_codes']).isNotEmpty
        ? strings(p['quality_hint_codes']).map((h) => t('h_$h')).toList()
        : strings(p['quality_hints']);

    String faceText(Map<String, dynamic> f) {
      if (f.isEmpty) return '?';
      if (f['used'] == true && str(f['text']).isNotEmpty) return str(f['text']);
      if (isNum(f['blank_support']) && (f['blank_support'] as num) >= 6) return t('blank_face');
      return str(f['text']).isNotEmpty ? t('unsure_read', {'t': str(f['text'])}) : t('unreadable');
    }

    final s1 = asMap(asMap(debug['side1'])['imprint']);
    final s2 = asMap(asMap(debug['side2'])['imprint']);
    final box = boxOf(p['box']);

    final message = p['message_key'] == null
        ? str(p['message'])
        : t('m_${p['message_key']}', {'text': str(asMap(p['message_params'])['text'])});

    final dur = controller.durCards[i];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        // a Container insets its child by the border: the 18 px padding starts after the 6 px stripe
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: flowStatusColors[st]!, width: 6)),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // card-head
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: flowNumColors[st], shape: BoxShape.circle),
                      child: Text(sides ? '↻' : '${i + 1}',
                          style: _S.style(size: 14, weight: FontWeight.w700, color: Colors.white)),
                    ),
                    const SizedBox(width: 10),
                    _Badge(status: st, label: t('st_$st'), upper: t.isEnglish),
                    const Spacer(),
                    Text(
                      sides
                          ? t('both_sides')
                          : t('box', {'s': fixed(p['box_score'], 2)}) + (p['box_quality'] == 'low' ? t('weak') : ''),
                      style: _S.style(size: 12, color: _S.gray),
                    ),
                  ],
                ),
              ),
              if (box != null) _CompareBlock(controller: controller, result: result, pill: p, box: box, t: t),
              ...title,
              if (p['_by_sides'] == true)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(999)),
                    child: Text(t('by_sides'),
                        style: _S.style(size: 11, weight: FontWeight.w600, color: const Color(0xFF047857))),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(message, style: _S.style(size: 14, color: _S.gray700, height: 1.45)),
              ),
              if (p['source'] == 'national_list') _Warn(t('national_note')),
              for (final h in hints) _Warn(h),
              if (p['imprint_conflict'] == true) _Warn(t('conflict')),
              if (chosen != null) _ChosenBox(pill: p, code: chosen, t: t, face: _face),
              if (dur != null) _DurBox(state: dur, t: t, explain: controller.explainFor(dur, t.lang)),
              if (choices.isNotEmpty && chosen == null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(t('choices_title'),
                            style: _S.style(size: 13, weight: FontWeight.w600, color: _S.gray700)),
                      ),
                      for (final c in choices)
                        _ChoiceRow(
                          controller: controller,
                          choice: c,
                          face: _face,
                          t: t,
                          onChoose: () => controller.choose(result, i, str(c['code'])),
                        ),
                    ],
                  ),
                ),
              if (canFlip)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FlipButton(
                          label: (choices.isNotEmpty ? t('not_sure') : '') + t('flip'),
                          semantics: t('a_flip', {'n': i + 1}),
                          onTap: () => controller.flip(result, i, gallery: false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FlipButton(
                        label: t('flip_gallery'),
                        semantics: t('a_flip_gallery', {'n': i + 1}),
                        gallery: true,
                        onTap: () => controller.flip(result, i, gallery: true),
                      ),
                    ],
                  ),
                ),
              // meta
              Container(
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.only(top: 14),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF0F0F0)))),
                child: _MetaGrid(items: [
                  if (sides) ...[
                    (t('l_side1'), TextSpan(text: faceText(s1)), true),
                    (t('l_side2'), TextSpan(text: faceText(s2)), true),
                  ] else
                    (t('l_imprint'), imprintVal, true),
                  (t('l_ocr'), ocrVal, true),
                  (t('l_looks'), TextSpan(text: apVal), false),
                  (t('l_backed'), TextSpan(text: voters), false),
                  if (hasDrug && tied.isEmpty) ...[
                    if (str(d['shape']).isNotEmpty) (t('l_shape'), TextSpan(text: str(d['shape'])), false),
                    if (str(d['color1']).isNotEmpty)
                      (t('l_color'), TextSpan(text: str(d['color1']) + (str(d['color2']).isNotEmpty ? ', ${str(d['color2'])}' : '')), false),
                    (t('l_kcode'), TextSpan(text: str(d['code'])), false),
                    if (str(d['item_seq']).isNotEmpty) (t('l_itemseq'), TextSpan(text: str(d['item_seq'])), false),
                  ],
                ]),
              ),
              if (cands.isNotEmpty && choices.isEmpty)
                _Details(
                  summary: st == 'unknown' ? t('closest') : t('other_cands'),
                  child: Column(
                    children: [
                      for (var k = 0; k < cands.length; k++)
                        _AltRow(cand: cands[k], last: k == cands.length - 1, voter: _voter),
                    ],
                  ),
                ),
              _Details(
                summary: t('model_details'),
                child: _ModelDetails(debug: debug, t: t),
              ),
            ],
          ),
      ),
    );
  }

  static final _nameKo = _S.style(size: 21, weight: FontWeight.w700, height: 1.25);
  static final _nameEn = _S.style(size: 14, color: _S.gray);
  static final _mutedValue = _S.style(size: 14, color: _S.gray, weight: FontWeight.w400);
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

class _Badge extends StatelessWidget {
  const _Badge({required this.status, required this.label, required this.upper});

  final String status;
  final String label;
  final bool upper;

  static const _colors = {
    'confirmed': (Color(0xFFD1FAE5), Color(0xFF065F46)),
    'unsure': (Color(0xFFFEF3C7), Color(0xFF92400E)),
    'unknown': (Color(0xFFFEE2E2), Color(0xFF991B1B)),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        upper ? label.toUpperCase() : label,
        style: _S.style(size: 12, weight: FontWeight.w600, color: fg, letterSpacing: 0.3),
      ),
    );
  }
}

class _Warn extends StatelessWidget {
  const _Warn(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: _S.style(size: 13, color: const Color(0xFF92400E), height: 1.4)),
    );
  }
}

/// "Your photo" | "Predicted image".
class _CompareBlock extends StatelessWidget {
  const _CompareBlock({
    required this.controller,
    required this.result,
    required this.pill,
    required this.box,
    required this.t,
  });

  final FlowController controller;
  final FlowResult result;
  final Map<String, dynamic> pill;
  final List<double> box;
  final FlowText t;

  @override
  Widget build(BuildContext context) {
    final d = asMap(pill['drug']);
    final tied = asList(pill['tied']).length;
    final front = result.front;
    final CustomPainter crop = result.sides && front != null
        ? SidesPainter(
            front: front,
            back: result.photo,
            backBox: box,
            label1: t('c_side1'),
            label2: t('c_side2'),
            fitInSquare: true,
          )
        : PillCropPainter(photo: result.photo, data: result.data, box: box);
    final Widget right = d.isNotEmpty && tied == 0
        ? _OfficialSquare(url: controller.api.officialPhotoUrl(str(d['code'])), missing: t('no_official'))
        : _NoneSquare(tied > 0 ? t('n_possible', {'n': tied}) : t('no_prediction'));

    Widget cell(String title, Widget body) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(title, style: _S.style(size: 12, weight: FontWeight.w600, color: _S.gray)),
              ),
              AspectRatio(aspectRatio: 1, child: body),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cell(
            t('your_photo'),
            _Framed(
              child: Semantics(label: t('your_pill'), image: true, child: CustomPaint(painter: crop)),
            ),
          ),
          const SizedBox(width: 10),
          cell(t('predicted_img'), right),
        ],
      ),
    );
  }
}

class _Framed extends StatelessWidget {
  const _Framed({required this.child, this.radius = 10});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _S.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _OfficialSquare extends StatelessWidget {
  const _OfficialSquare({required this.url, required this.missing});

  final String url;
  final String missing;

  @override
  Widget build(BuildContext context) {
    return _Framed(
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _NoneSquare(missing),
      ),
    );
  }
}

/// .cmp-none: a dashed square with a short note.
class _NoneSquare extends StatelessWidget {
  const _NoneSquare(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRect(),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: Text(text, textAlign: TextAlign.center, style: _S.style(size: 12, color: _S.gray)),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), const Radius.circular(10));
    final paint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 3, metric.length)), paint);
        d += 6;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.controller,
    required this.choice,
    required this.face,
    required this.t,
    required this.onChoose,
  });

  final FlowController controller;
  final Map<String, dynamic> choice;
  final String Function(Object?) face;
  final FlowText t;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final c = choice;
    final code = str(c['code']);
    final name = str(c['name_ko']).isNotEmpty ? str(c['name_ko']) : code;
    final metaStyle = _S.style(size: 12, color: _S.gray);
    final bold = _S.style(size: 12, color: _S.gray, weight: FontWeight.w700);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: _S.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 54,
            child: _Framed(
              radius: 6,
              child: Image.network(
                controller.api.officialPhotoUrl(code),
                fit: BoxFit.contain,
                semanticLabel: '${t('official_photo')}: $name',
                errorBuilder: (_, _, _) => const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: _S.style(size: 15, weight: FontWeight.w700)),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text.rich(TextSpan(style: metaStyle, children: [
                    TextSpan(text: '${t('front')} '),
                    TextSpan(text: face(c['front']), style: bold),
                    TextSpan(text: ' · ${t('back_face')} '),
                    TextSpan(text: face(c['back']), style: bold),
                    if (str(c['size_mm']).isNotEmpty) TextSpan(text: ' · ${str(c['size_mm'])}'),
                  ])),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '${str(c['shape'])} ${str(c['color1'])}${str(c['color2']).isNotEmpty ? ', ${str(c['color2'])}' : ''} · $code',
                    style: metaStyle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: t('a_choose', {'name': name}),
            excludeSemantics: true,
            child: Material(
              color: _S.teal,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onChoose,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Text(t('this_one'),
                      style: _S.style(size: 14, weight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChosenBox extends StatelessWidget {
  const _ChosenBox({required this.pill, required this.code, required this.t, required this.face});

  final Map<String, dynamic> pill;
  final String code;
  final FlowText t;
  final String Function(Object?) face;

  @override
  Widget build(BuildContext context) {
    final c = maps(pill['candidates']).firstWhere((x) => x['code'] == code, orElse: () => {'code': code});
    final metaStyle = _S.style(size: 12, color: _S.gray);
    final bold = _S.style(size: 12, color: _S.gray, weight: FontWeight.w700);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        border: Border.all(color: const Color(0xFF6EE7B7)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(999)),
            child: Text(
              t.isEnglish ? t('chosen').toUpperCase() : t('chosen'),
              style: _S.style(size: 11, weight: FontWeight.w700, color: const Color(0xFF065F46), letterSpacing: 0.3),
            ),
          ),
          Text(str(c['name_ko']).isNotEmpty ? str(c['name_ko']) : code, style: _PillCard._nameKo),
          if (str(c['name_en']).isNotEmpty) Text(str(c['name_en']), style: _PillCard._nameEn),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text.rich(TextSpan(style: metaStyle, children: [
              TextSpan(text: '${t('front')} '),
              TextSpan(text: face(c['front']), style: bold),
              TextSpan(text: ' · ${t('back_face')} '),
              TextSpan(text: face(c['back']), style: bold),
              if (str(c['size_mm']).isNotEmpty) TextSpan(text: ' · ${str(c['size_mm'])}'),
              TextSpan(text: ' · $code'),
            ])),
          ),
        ],
      ),
    );
  }
}

class _FlipButton extends StatelessWidget {
  const _FlipButton({
    required this.label,
    required this.semantics,
    required this.onTap,
    this.gallery = false,
  });

  final String label;
  final String semantics;
  final VoidCallback onTap;
  final bool gallery;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: Material(
        color: gallery ? Colors.white : const Color(0xFFFFF7ED),
        shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: Color(0xFFFDBA74))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: gallery ? 14 : 12, vertical: 12),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: _S.style(size: gallery ? 14 : 15, weight: FontWeight.w600, color: const Color(0xFF9A3412)),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaGrid extends StatelessWidget {
  const _MetaGrid({required this.items});

  final List<(String, InlineSpan, bool)> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (label, value, mono) in items)
              SizedBox(
                width: w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(label, style: _S.style(size: 12, color: _S.gray)),
                    ),
                    Text.rich(
                      TextSpan(
                        style: mono ? _S.mono() : _S.style(size: 14, weight: FontWeight.w500),
                        children: [value],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// `<details><summary>` of the page: closed until tapped.
class _Details extends StatefulWidget {
  const _Details({required this.summary, required this.child});

  final String summary;
  final Widget child;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(_open ? Icons.arrow_drop_down : Icons.arrow_right, size: 18, color: _S.gray),
                  Expanded(child: Text(widget.summary, style: _S.style(size: 13, color: _S.gray))),
                ],
              ),
            ),
          ),
          if (_open) widget.child,
        ],
      ),
    );
  }
}

class _AltRow extends StatelessWidget {
  const _AltRow({required this.cand, required this.last, required this.voter});

  final Map<String, dynamic> cand;
  final bool last;
  final String Function(Object?) voter;

  @override
  Widget build(BuildContext context) {
    final c = cand;
    final voters = strings(c['voters']);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text.rich(TextSpan(
              style: _S.style(size: 13, color: _S.gray600),
              children: [
                TextSpan(text: str(c['name_ko']).isNotEmpty ? str(c['name_ko']) : str(c['code'])),
                TextSpan(text: ' ${str(c['code'])}', style: _S.style(size: 13, color: _S.gray)),
              ],
            )),
          ),
          const SizedBox(width: 12),
          Text(
            'cos ${fixed(c['score'], 2)}${voters.isNotEmpty ? ' · ${voters.map(voter).join('+')}' : ''}',
            style: _S.style(size: 13, color: _S.gray),
          ),
        ],
      ),
    );
  }
}

class _ModelDetails extends StatelessWidget {
  const _ModelDetails({required this.debug, required this.t});

  final Map<String, dynamic> debug;
  final FlowText t;

  @override
  Widget build(BuildContext context) {
    final cl = asMap(debug['classifiers']);
    final style = _S.style(size: 12, color: _S.gray, height: 1.6);
    final bold = _S.style(size: 12, color: _S.gray, height: 1.6, weight: FontWeight.w700);
    final lines = <InlineSpan>[];
    for (final n in ['cnn16', 'effb0']) {
      final c = asMap(cl[n]);
      if (c.isEmpty) continue;
      if (lines.isNotEmpty) lines.add(const TextSpan(text: '\n'));
      lines.add(TextSpan(text: '$n: ${str(c['top'])} cos ${fixed(c['cos'], 3)} · gap ${fixed(c['gap'], 3)} · '));
      lines.add(c['votes'] == true ? TextSpan(text: t('votes'), style: bold) : TextSpan(text: t('abstains')));
    }
    final reads = asList(debug['reader_reads'])
        .whereType<List>()
        .map((r) => '${_at(r, 0)}°: ${_at(r, 1).isEmpty ? '∅' : _at(r, 1)} (${_at(r, 2)})')
        .join('\n');
    final tries = asList(debug['ocr_tries'])
        .whereType<List>()
        .map((r) => '${_at(r, 0)}°: ${_at(r, 1)} (${_at(r, 2)})${_at(r, 3).isNotEmpty ? ' → ${_at(r, 3)}' : ''}')
        .join('\n');
    return Text.rich(TextSpan(style: style, children: [
      ...lines,
      TextSpan(text: '\n\n${t('reader_reads')}:\n${reads.isEmpty ? '—' : reads}'),
      TextSpan(text: '\n\n${t('ocr_tries')}:\n${tries.isEmpty ? '—' : tries}'),
    ]));
  }

  static String _at(List r, int k) => k < r.length && r[k] != null ? '${r[k]}' : '';
}

// ---------------------------------------------------------------------------------------------
// DUR

class _DurAlertBox extends StatelessWidget {
  const _DurAlertBox({required this.alert, required this.t});

  final DurAlert alert;
  final FlowText t;

  @override
  Widget build(BuildContext context) {
    final (bg, border, ink) = alert.red
        ? (const Color(0xFFFEF2F2), const Color(0xFFFCA5A5), const Color(0xFF7F1D1D))
        : (const Color(0xFFFFFBEB), const Color(0xFFFCD34D), const Color(0xFF78350F));
    final style = _S.style(size: 14, color: ink, height: 1.45);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkupText(t(alert.titleKey, alert.titleParams), style: style),
          if (alert.plainKey != null) Text(t(alert.plainKey!, alert.plainParams), style: style),
          if (alert.group.isNotEmpty) Text(alert.group, style: style),
          if (alert.detail.isNotEmpty) _DurDetail(alert.detail, t: t),
        ],
      ),
    );
  }
}

class _DurDetail extends StatelessWidget {
  const _DurDetail(this.text, {required this.t});

  final String text;
  final FlowText t;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(TextSpan(
        style: _S.style(size: 13, color: _S.gray700, height: 1.45),
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: const Color(0xFFEEF2F7), borderRadius: BorderRadius.circular(4)),
              child: Text(t('original'), style: _S.style(size: 10, weight: FontWeight.w700, color: _S.gray600)),
            ),
          ),
          TextSpan(text: text),
        ],
      )),
    );
  }
}

class _DurBox extends StatelessWidget {
  const _DurBox({required this.state, required this.t, this.explain});

  final DurCardState state;
  final FlowText t;

  /// The server's plain explanation of this drug's own warnings, or null.
  final String? explain;

  @override
  Widget build(BuildContext context) {
    final none = _S.style(size: 13, color: _S.gray);
    final note = _S.style(size: 12, color: _S.gray, fontStyle: FontStyle.italic);
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(TextSpan(
          style: _S.style(size: 13, weight: FontWeight.w700),
          children: [
            TextSpan(text: t('dur_title')),
            TextSpan(text: ' 식약처', style: _S.style(size: 13, weight: FontWeight.w500, color: _S.gray)),
          ],
        )),
      ),
    ];
    Widget noteText(String s) => Padding(padding: const EdgeInsets.only(top: 8), child: Text(s, style: note));

    if (state.checking) {
      children.add(Text(t('dur_checking'), style: none));
    } else {
      if (state.pairOnly) children.add(noteText(t('dur_pair_note')));
      final it = state.item;
      if (it == null) {
        children.add(Text(t(state.whyKey ?? 'dur_not_checked'), style: none));
      } else {
        if (state.partial) children.add(noteText(t('dur_partial')));
        if (it['listed'] != true) {
          children.add(Text(t('dur_none'), style: none));
        } else {
          final ws = maps(it['warnings']);
          if (explain != null && ws.isNotEmpty) children.add(_ExplainBox(text: explain!, t: t));
          for (var k = 0; k < ws.length; k++) {
            children.add(_DurWarning(w: ws[k], first: k == 0, t: t));
          }
          if (ws.isEmpty) children.add(Text(t('dur_no_product'), style: none));
          if (it['resolved_by'] == 'same_ingredient' && str(it['proxy_name']).isNotEmpty) {
            children.add(noteText(t('dur_proxy', {'name': str(it['proxy_name'])})));
          }
        }
        final tp = maps(it['taboo_partners']);
        if (tp.isNotEmpty) {
          final names = tp.take(8).map((x) => str(x['ingredient'])).join(', ');
          children
            ..add(_PTitle(t('taboo_title')))
            ..add(Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(t('taboo_plain'), style: _S.style(size: 14, height: 1.5)),
            ))
            ..add(Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                names + (tp.length > 8 ? ' ${t('taboo_more', {'n': tp.length - 8})}' : ''),
                style: _S.style(size: 13, weight: FontWeight.w600),
              ),
            ));
        }
        final pr = asMap(it['product']);
        if (pr.isNotEmpty) children.addAll(_product(pr));
      }
    }
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  List<Widget> _product(Map<String, dynamic> pr) {
    final ingr = maps(pr['ingredients']).map((g) {
      final amount = str(g['amount']);
      final unit = str(g['unit']);
      return str(g['name']) + (amount.isNotEmpty ? ' $amount${unit.isNotEmpty ? ' $unit' : ''}' : '');
    }).join(', ');
    final rows = [
      ('p_name', str(pr['name'])),
      ('p_company', str(pr['company'])),
      ('p_otc', str(pr['otc'])),
      ('p_class', str(pr['class_name'])),
      ('p_chart', str(pr['chart'])),
      ('p_ingr', ingr),
      ('p_storage', str(pr['storage'])),
      ('p_valid', str(pr['valid_term'])),
      ('p_pack', str(pr['pack_unit'])),
      ('p_permit', str(pr['permit_date'])),
    ].where((r) => r.$2.isNotEmpty);
    final docs = asMap(pr['docs']);
    final itemSeq = str(pr['item_seq']);
    final links = [
      ('d_efficacy', str(docs['efficacy'])),
      ('d_usage', str(docs['usage'])),
      ('d_caution', str(docs['caution'])),
      // 식약처 full drug page (the health.kr insert links often return errors)
      ('d_detail',
          itemSeq.isNotEmpty ? 'https://nedrug.mfds.go.kr/pbp/CCBBB01/getItemDetail?itemSeq=${Uri.encodeComponent(itemSeq)}' : ''),
    ].where((l) => RegExp(r'^https?://').hasMatch(l.$2)).toList();
    return [
      _PTitle(t('p_title')),
      for (final (k, v) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 76, child: Text(t(k), style: _S.style(size: 13, color: _S.gray))),
              const SizedBox(width: 10),
              Expanded(child: Text(v, style: _S.style(size: 13))),
            ],
          ),
        ),
      if (links.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (k, url) in links)
                Material(
                  color: const Color(0xFFECFDF5),
                  shape: const StadiumBorder(side: BorderSide(color: Color(0xFFA7F3D0))),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Text(t(k), style: _S.style(size: 13, weight: FontWeight.w600, color: _S.teal)),
                    ),
                  ),
                ),
            ],
          ),
        ),
    ];
  }
}

/// `/v1/dur/explain` above the warnings: marked as written by AI and not reviewed by a pharmacist,
/// so the fixed texts and the 식약처 original below stay the reference.
class _ExplainBox extends StatelessWidget {
  const _ExplainBox({required this.text, required this.t});

  final String text;
  final FlowText t;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        border: Border.all(color: const Color(0xFFA7F3D0)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('dur_explain_title'), style: _S.style(size: 12, weight: FontWeight.w700, color: _S.teal)),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(text, style: _S.style(size: 14, height: 1.5)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(t('dur_explain_note'), style: _S.style(size: 12, color: _S.gray, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _PTitle extends StatelessWidget {
  const _PTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14, bottom: 6),
      padding: const EdgeInsets.only(top: 10),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
      child: Text(text, style: _S.style(size: 13, weight: FontWeight.w700)),
    );
  }
}

class _DurWarning extends StatelessWidget {
  const _DurWarning({required this.w, required this.first, required this.t});

  final Map<String, dynamic> w;
  final bool first;
  final FlowText t;

  @override
  Widget build(BuildContext context) {
    final type = str(w['type']);
    final ingredient = str(w['ingredient']);
    final group = str(w['group']);
    final plain = t.plain(type);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: first ? null : const Border(top: BorderSide(color: Color(0xFFEEF2F7))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFFFEDD5), borderRadius: BorderRadius.circular(999)),
                child: Text(type, style: _S.style(size: 12, weight: FontWeight.w700, color: const Color(0xFF9A3412))),
              ),
              if (!(t.lang == 'ko') && str(w['type_en']).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(str(w['type_en']), style: _S.style(size: 12, color: _S.gray)),
                ),
            ],
          ),
          if (plain != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                plain
                    .split('{ingr}')
                    .join(ingredient.isNotEmpty ? ingredient : t('this_ingr'))
                    .split('{group}')
                    .join(group.isNotEmpty ? group : t('same_effect')),
                style: _S.style(size: 14, height: 1.5),
              ),
            ),
          if (ingredient.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                ingredient + (group.isNotEmpty ? ' · $group' : ''),
                style: _S.style(size: 13, weight: FontWeight.w600),
              ),
            ),
          if (str(w['detail']).isNotEmpty) _DurDetail(str(w['detail']), t: t),
        ],
      ),
    );
  }
}
