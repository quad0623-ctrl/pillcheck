import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/flow/flow_api.dart';
import 'package:pillcheck/flow/flow_data.dart';
import 'package:pillcheck/models/identify_models.dart' show HistoryEntry;
import 'package:pillcheck/services/history_store.dart';

/// The photo the user took or chose, decoded once for drawing and sent as-is.
class FlowPhoto {
  FlowPhoto(this.upload, this.image);

  final FlowUpload upload;
  final ui.Image image;

  int get width => image.width;
  int get height => image.height;

  static Future<FlowPhoto> fromFile(XFile file) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final name = file.name.trim().isEmpty ? 'capture.jpg' : file.name.trim();
    return FlowPhoto(FlowUpload(bytes, name), frame.image);
  }
}

/// The pill whose other side is being photographed (`flipTarget` of `/ui`).
class FlowFront {
  const FlowFront(this.photo, this.box, this.index);

  final FlowPhoto photo;
  final List<double> box;
  final int index;
}

/// The full-photo card that a both-sides answer replaced: a choice made there goes back to it.
class FlowHome {
  const FlowHome(this.result, this.index, this.pill);

  final FlowResult result;
  final int index;
  final Map<String, dynamic> pill;
}

/// One answer on screen: a full photo, or both sides of one pill.
class FlowResult {
  FlowResult(this.data, this.photo, {this.front}) : pills = maps(data['pills']);

  final Map<String, dynamic> data;
  final FlowPhoto photo;
  final FlowFront? front;
  final List<Map<String, dynamic>> pills;

  /// Choices made on this result (kept across redraws) and those already sent as feedback.
  final Map<int, String> chosen = {};
  final Map<int, String> sent = {};
  FlowHome? home;
  bool historySaved = false;

  bool get sides => front != null;
}

class FlowError {
  const FlowError(this.keys, {this.params = const {}, this.again, this.waitS = 0});

  /// Message keys, joined by a blank line (e_unreachable + e_tailscale).
  final List<String> keys;
  final Map<String, Object?> params;

  /// Sends the same photo again ("Try again"); null when only "Back" makes sense.
  final Future<void> Function()? again;
  final int waitS;
}

/// The DUR box of one card.
class DurCardState {
  const DurCardState.checking()
      : checking = true,
        code = '',
        pairOnly = false,
        item = null,
        partial = false,
        whyKey = null;

  const DurCardState({
    required this.code,
    required this.pairOnly,
    this.item,
    this.partial = false,
    this.whyKey,
  }) : checking = false;

  final bool checking;
  final String code;
  final bool pairOnly;
  final Map<String, dynamic>? item;
  final bool partial;

  /// Why there is no answer for this drug; never "no warnings".
  final String? whyKey;
}

/// A red (병용금기) or amber (효능군중복, unchecked pairs) banner above the cards.
class DurAlert {
  const DurAlert({
    required this.red,
    required this.titleKey,
    this.titleParams = const {},
    this.plainKey,
    this.plainParams = const {},
    this.detail = '',
    this.group = '',
  });

  final bool red;
  final String titleKey;
  final Map<String, Object?> titleParams;
  final String? plainKey;
  final Map<String, Object?> plainParams;
  final String detail;
  final String group;
}

enum FlowView { home, loading, result, error }

typedef FlowPicker = Future<XFile?> Function(ImageSource source);

/// Full-resolution still from the phone camera or gallery, as on the page (MAX_EDGE 3072, JPEG 0.92).
Future<XFile?> defaultFlowPicker(ImageSource source) {
  return ImagePicker().pickImage(
    source: source,
    preferredCameraDevice: CameraDevice.rear,
    maxWidth: 3072,
    maxHeight: 3072,
    imageQuality: 92,
  );
}

/// The state machine of `/ui`: start page, spinner, result, error.
class FlowController extends ChangeNotifier {
  FlowController({FlowApi? api, FlowPicker? picker, this.onHistoryChanged})
      : api = api ?? FlowApi(),
        _pick = picker ?? defaultFlowPicker;

  final FlowApi api;
  final FlowPicker _pick;
  final VoidCallback? onHistoryChanged;

  FlowView view = FlowView.home;
  String loadingKey = 'finding';
  FlowError? error;

  /// The last full-photo result (`last`) and the result on screen (`shown`).
  FlowResult? last;
  FlowResult? shown;

  /// Bumped on every new result, so the page scrolls back to the top.
  int resultGeneration = 0;

  Map<int, DurCardState> durCards = {};
  List<DurAlert> durAlerts = [];

  /// Language of the plain explanations (`ko` or `en`); null asks for none. Set by the screen.
  String? explainLang;

  /// `/v1/dur/explain` texts by drug code, written in [durExplainLang].
  Map<String, String> durExplain = {};
  String? durExplainLang;

  FlowCancelToken? _busy;
  FlowCancelToken? _durReq;
  bool _picking = false;

  // ---- photos ----

  Future<void> takePhoto() => _pickAndRun(ImageSource.camera, null);

  Future<void> choosePhoto() => _pickAndRun(ImageSource.gallery, null);

  /// The other side of pill [index]: camera, or a photo already in the gallery.
  Future<void> flip(FlowResult r, int index, {required bool gallery}) async {
    if (index < 0 || index >= r.pills.length) return;
    final box = boxOf(r.pills[index]['box']);
    if (box == null) return;
    await _pickAndRun(
      gallery ? ImageSource.gallery : ImageSource.camera,
      FlowFront(r.photo, box, index),
    );
  }

  Future<void> _pickAndRun(ImageSource source, FlowFront? target) async {
    if (_picking) return;
    _picking = true;
    XFile? file;
    try {
      file = await _pick(source);
    } catch (_) {
      file = null; // permission refused or picker failed: stay where we are
    } finally {
      _picking = false;
    }
    if (file == null) return;
    FlowPhoto photo;
    try {
      photo = await FlowPhoto.fromFile(file);
    } catch (_) {
      _showError(const FlowError(['e_open'])); // e.g. a HEIC the decoder cannot open
      return;
    }
    if (target != null) {
      await _runSides(target, photo);
    } else {
      await _run(photo);
    }
  }

  // ---- requests ----

  FlowCancelToken _startBusy(String key) {
    _busy?.cancel();
    final job = FlowCancelToken();
    _busy = job;
    loadingKey = key;
    view = FlowView.loading;
    notifyListeners();
    return job;
  }

  /// Cancel: stop waiting, back to what was on screen (the last result, or the start page).
  void cancelBusy() {
    _busy?.cancel();
    _busy = null;
    view = shown != null ? FlowView.result : FlowView.home;
    notifyListeners();
  }

  Future<void> _run(FlowPhoto photo) async {
    final job = _startBusy('finding');
    Map<String, dynamic> data;
    try {
      data = await api.identify(photo.upload, job);
    } on FlowCancelled {
      return;
    } on FlowRequestError catch (e) {
      if (job != _busy) return;
      _busy = null;
      _showError(FlowError(
        failKeys(e, 'identify'),
        params: failParams(e),
        again: e.canResend ? () => _run(photo) : null,
        waitS: e.retryAfter ?? 0,
      ));
      return;
    }
    if (job != _busy) return;
    _busy = null;
    if (!_checkFormat(data)) return;
    final r = FlowResult(data, photo);
    _showResult(r);
    last = r;
  }

  Future<void> _runSides(FlowFront target, FlowPhoto back) async {
    final job = _startBusy('combining');
    Map<String, dynamic> data;
    try {
      data = await api.identifySides(target.photo.upload, target.box, back.upload, job);
    } on FlowCancelled {
      return;
    } on FlowRequestError catch (e) {
      if (job != _busy) return;
      _busy = null;
      _showError(FlowError(
        failKeys(e, 'sides'),
        params: failParams(e),
        again: e.canResend ? () => _runSides(target, back) : null,
        waitS: e.retryAfter ?? 0,
      ));
      return;
    }
    if (job != _busy) return;
    _busy = null;
    if (!_checkFormat(data)) return;
    final r = FlowResult(data, back, front: target);
    _showResult(r);
    // The flipped pill on the main photo takes the both-sides answer when it names a drug, so going
    // back to the full photo shows the name (it keeps its box and number there).
    final home = last;
    final sp = r.pills.isNotEmpty ? r.pills.first : null;
    if (home != null &&
        identical(home.photo, target.photo) &&
        sp != null &&
        sp['status'] != 'unknown' &&
        sp['reason'] != 'sides_differ' &&
        target.index < home.pills.length) {
      final orig = home.pills[target.index];
      final rep = <String, dynamic>{
        ...sp,
        'box': orig['box'],
        'box_score': orig['box_score'],
        'box_quality': orig['box_quality'],
        '_by_sides': true,
      };
      home.pills[target.index] = rep;
      home.chosen.remove(target.index);
      home.sent.remove(target.index);
      r.home = FlowHome(home, target.index, rep);
    }
  }

  bool _checkFormat(Map<String, dynamic> data) {
    if (data['pills'] is! List || data['image'] is! Map) {
      _showError(const FlowError(['e_old']));
      return false;
    }
    return true;
  }

  // ---- screens ----

  void _showResult(FlowResult r) {
    _newDurReq();
    shown = r;
    view = FlowView.result;
    resultGeneration++;
    durCards = {};
    durAlerts = [];
    notifyListeners();
    refreshDur(r);
  }

  void _showError(FlowError e) {
    error = e;
    view = FlowView.error;
    notifyListeners();
  }

  /// "Back" on the error page.
  void dismissError() {
    error = null;
    view = shown != null ? FlowView.result : FlowView.home;
    notifyListeners();
  }

  void retryFromError() {
    final again = error?.again;
    if (again == null) return;
    error = null;
    again();
  }

  void backToFull() {
    final l = last;
    if (l != null) _showResult(l);
  }

  void goHome() {
    view = FlowView.home;
    notifyListeners();
  }

  /// Android back: spinner -> cancel, error -> back, both sides -> full photo, result -> start.
  /// False when the start page is showing (the app may close).
  bool handleBack() {
    switch (view) {
      case FlowView.loading:
        cancelBusy();
        return true;
      case FlowView.error:
        dismissError();
        return true;
      case FlowView.result:
        if ((shown?.sides ?? false) && last != null) {
          backToFull();
        } else {
          goHome();
        }
        return true;
      case FlowView.home:
        return false;
    }
  }

  // ---- choices ----

  Future<void> choose(FlowResult r, int i, String code) async {
    if (i < 0 || i >= r.pills.length) return;
    final p = r.pills[i];
    r.chosen[i] = code;
    // chosen in the both-sides view: the card it replaced on the full photo takes the same choice
    final home = r.home;
    if (home != null && identical(home.result.pills[home.index], home.pill)) {
      home.result.chosen[home.index] = code;
      home.result.sent[home.index] = code;
    }
    notifyListeners();
    refreshDur(r);
    // one /v1/feedback per pill and choice: a redraw or the same tap again sends nothing
    if (r.sent[i] == code) return;
    r.sent[i] = code;
    await api.feedback({
      'chosen': code,
      'status': p['status'],
      'candidates': maps(p['candidates']).map((x) => x['code']).toList(),
      'evidence': {
        'imprint': p['imprint'],
        'ocr': p['ocr'],
        'appearance': asMap(p['appearance'])['measured'],
        'sides': r.sides,
        'reason': p['reason'],
      },
    });
  }

  // ---- DUR ----

  FlowCancelToken _newDurReq() {
    _durReq?.cancel();
    return _durReq = FlowCancelToken();
  }

  /// The drug of each card whose DUR is shown: identified, chosen, or a both-sides pair match.
  ({Map<int, String> byPill, Set<int> pairOnly}) durTargets(FlowResult r) {
    final byPill = <int, String>{};
    final pairOnly = <int>{};
    for (var i = 0; i < r.pills.length; i++) {
      final p = r.pills[i];
      final drug = asMap(p['drug']);
      final code = str(drug['code']);
      final tied = asList(p['tied']).isNotEmpty;
      if (r.chosen[i] != null) {
        byPill[i] = r.chosen[i]!;
      } else if (p['status'] == 'confirmed' && code.isNotEmpty && !tied) {
        byPill[i] = code;
      } else if (p['status'] == 'unsure' &&
          code.isNotEmpty &&
          !tied &&
          asList(p['choices']).isEmpty &&
          asMap(p['national'])['match'] == 'pair_exact') {
        // (0.11.4) both faces photographed and only one drug carries both imprints: still "unsure",
        // but its DUR is shown, with a note to check the pill
        byPill[i] = code;
        pairOnly.add(i);
      }
    }
    return (byPill: byPill, pairOnly: pairOnly);
  }

  Future<void> refreshDur(FlowResult r) async {
    final req = _newDurReq();
    bool stale() => req != _durReq || !identical(shown, r);
    final targets = durTargets(r);
    final byPill = targets.byPill;
    final codes = byPill.values.toSet().toList();
    durAlerts = [];
    durExplain = {};
    durExplainLang = null;
    if (codes.isEmpty) {
      durCards = {};
      notifyListeners();
      return;
    }
    durCards = {for (final i in byPill.keys) i: const DurCardState.checking()};
    notifyListeners();

    final m = await _durLookup(codes, req);
    if (m == null || stale()) return;
    if (!m.enabled) {
      durCards = {};
      notifyListeners();
      return;
    }
    final cards = <int, DurCardState>{};
    byPill.forEach((i, code) {
      final pair = targets.pairOnly.contains(i);
      final it = m.items[code];
      if (it == null) {
        final why = m.unknown.contains(code)
            ? 'dur_not_checked'
            : m.errors.containsKey(code)
                ? 'dur_lookup_fail'
                : m.failed == 'load'
                    ? 'dur_load_fail'
                    : m.failed != null
                        ? 'dur_lookup_fail'
                        : 'dur_not_checked';
        cards[i] = DurCardState(code: code, pairOnly: pair, whyKey: why);
      } else {
        cards[i] = DurCardState(code: code, pairOnly: pair, item: it, partial: m.partial.contains(code));
      }
    });

    String pillNo(Object? code) => byPill.entries
        .where((e) => e.value == '$code')
        .map((e) => '#${e.key + 1}')
        .join('/');
    final alerts = <DurAlert>[
      for (final x in m.inter.values)
        DurAlert(
          red: true,
          titleKey: 'dur_inter',
          titleParams: _pillPair(x, pillNo),
          plainKey: 'inter_plain',
          plainParams: {'a': str(x['ingredient']), 'b': str(x['with_ingredient'])},
          detail: str(x['detail']),
        ),
      for (final x in m.dups.values)
        DurAlert(
          red: false,
          titleKey: 'dur_dup',
          titleParams: _pillPair(x, pillNo),
          group: str(x['group']),
        ),
    ];
    // pairs no answer checked (a drug not looked up, a failed request): name those pills, so an empty
    // banner never reads as "no 병용금기 between them"
    final unchecked = <String>{};
    bool full(String c) => m.items.containsKey(c) && !m.partial.contains(c);
    for (var k = 0; k < codes.length; k++) {
      for (final b in codes.sublist(k + 1)) {
        final a = codes[k];
        if (m.pairs.contains(_pairKey(a, b))) continue;
        if (!full(a) || !full(b)) {
          unchecked.addAll([a, b].where((c) => !full(c)));
        } else {
          unchecked.addAll([a, b]);
        }
      }
    }
    if (unchecked.isNotEmpty) {
      alerts.add(DurAlert(
        red: false,
        titleKey: 'dur_inter_partial',
        titleParams: {'a': unchecked.map(pillNo).join(', ')},
      ));
    }
    durCards = cards;
    durAlerts = alerts;
    notifyListeners();
    await _loadExplain(m, req, stale);
  }

  /// The plain explanation of a card's drug, when one came back in [lang].
  String? explainFor(DurCardState s, String lang) =>
      s.code.isEmpty || durExplainLang != lang ? null : durExplain[s.code];

  /// Plain texts for each drug's own warnings (never 병용금기), written ahead on the server and not
  /// reviewed by a pharmacist. Best effort: without them a card keeps the fixed texts and the
  /// 식약처 original, and a server with the feature off answers `enabled: false`.
  Future<void> _loadExplain(_DurMerge m, FlowCancelToken req, bool Function() stale) async {
    final lang = explainLang;
    final codes = [
      for (final e in m.items.entries)
        if (!m.partial.contains(e.key) && maps(e.value['warnings']).isNotEmpty) e.key,
    ];
    if (lang == null || codes.isEmpty) return;
    final texts = <String, String>{};
    for (var k = 0; k < codes.length; k += 10) {
      Map<String, dynamic> res;
      try {
        res = await api.durExplain(codes.sublist(k, (k + 10).clamp(0, codes.length)), lang, req);
      } on FlowCancelled {
        return;
      } on FlowRequestError {
        if (stale()) return;
        continue;
      }
      if (stale()) return;
      if (res['enabled'] != true) break;
      asMap(res['summaries']).forEach((code, s) {
        final text = str(asMap(s)['text']).trim();
        if (text.isNotEmpty) texts[code] = text;
      });
    }
    if (texts.isEmpty) return;
    durExplain = texts;
    durExplainLang = lang;
    notifyListeners();
  }

  /// The server checks at most 10 codes per request and finds 병용금기 / 효능군중복 only between the
  /// codes of one request. More than 10: groups of 5, one request per pair of groups.
  static List<List<String>> durBatches(List<String> codes) {
    const batch = 10;
    if (codes.length <= batch) return [codes];
    final g = <List<String>>[];
    for (var k = 0; k < codes.length; k += batch ~/ 2) {
      g.add(codes.sublist(k, (k + batch ~/ 2).clamp(0, codes.length)));
    }
    final out = <List<String>>[];
    for (var a = 0; a < g.length; a++) {
      for (var b = a + 1; b < g.length; b++) {
        out.add([...g[a], ...g[b]]);
      }
    }
    return out;
  }

  static String _pairKey(String a, String b) => ([a, b]..sort()).join('\n');

  Future<_DurMerge?> _durLookup(List<String> codes, FlowCancelToken req) async {
    final m = _DurMerge();
    for (final batch in durBatches(codes)) {
      Map<String, dynamic> res;
      try {
        res = await api.durCheck(batch, req);
      } on FlowCancelled {
        return null;
      } on FlowRequestError catch (e) {
        if (req != _durReq) return null;
        if (e.http == null || e.timeout) {
          m.failed = 'load'; // unreachable or timed out: every other batch would wait as long
          break;
        }
        m.failed ??= 'lookup'; // 503 busy, 500, a bad body: the next batch may work
        continue;
      }
      if (req != _durReq) return null;
      if (res['enabled'] != true) {
        m.enabled = false;
        return m;
      }
      final items = asMap(res['items']);
      final unknown = strings(res['unknown_codes']).toSet();
      final skipped = strings(res['not_checked']).toSet();
      final errors = asMap(res['errors']);
      final good = <String>[];
      for (final c in batch) {
        if (unknown.contains(c)) {
          m.unknown.add(c);
          continue;
        }
        final it = items[c];
        if (skipped.contains(c) || it is! Map) continue;
        final item = it.cast<String, dynamic>();
        if (item['error'] != null && item['error'] != false) {
          if (!m.items.containsKey(c)) m.errors[c] = item;
          continue;
        }
        final ec = errors[c];
        final partial = item['partial'] == true ||
            (ec is List ? ec.isNotEmpty : (ec != null && ec != false && ec != ''));
        if (!m.items.containsKey(c) || (m.partial.contains(c) && !partial)) {
          m.items[c] = item;
          if (partial) {
            m.partial.add(c);
          } else {
            m.partial.remove(c);
          }
        }
        m.errors.remove(c);
        if (!partial) good.add(c);
      }
      for (var k = 0; k < good.length; k++) {
        for (final b in good.sublist(k + 1)) {
          m.pairs.add(_pairKey(good[k], b));
        }
      }
      for (final x in maps(res['interactions'])) {
        final xc = strings(x['codes']);
        if (xc.length < 2) continue;
        final key = [_pairKey(xc[0], xc[1]), x['ingredient'], x['with_ingredient']].join('\n');
        m.inter.putIfAbsent(key, () => x);
      }
      for (final x in maps(res['duplicates'])) {
        final xc = strings(x['codes']);
        if (xc.length < 2) continue;
        final key = [_pairKey(xc[0], xc[1]), x['group']].join('\n');
        m.dups.putIfAbsent(key, () => x);
      }
    }
    return m;
  }

  // ---- reference history ----

  /// The drug of each card that has one (identified or chosen), for the reference history.
  List<HistoryEntry> historyEntries(FlowResult r) {
    final now = DateTime.now();
    final out = <HistoryEntry>[];
    durTargets(r).byPill.forEach((i, code) {
      final p = r.pills[i];
      final cand = maps(p['candidates']).firstWhere(
        (c) => c['code'] == code,
        orElse: () => const {},
      );
      final drug = asMap(p['drug']);
      final src = cand.isNotEmpty ? cand : (drug['code'] == code ? drug : const <String, dynamic>{});
      final ko = str(src['name_ko']);
      final en = str(src['name_en']);
      out.add(HistoryEntry(
        id: '${now.millisecondsSinceEpoch}_$i',
        confirmedAt: now,
        kCode: code,
        name: ko.isNotEmpty ? ko : (en.isNotEmpty ? en : code),
        nameKo: ko,
        nameEn: en,
      ));
    });
    return out;
  }

  Future<int> saveToHistory(FlowResult r) async {
    final entries = historyEntries(r);
    for (final e in entries) {
      await HistoryStore.add(e);
    }
    r.historySaved = true;
    notifyListeners();
    onHistoryChanged?.call();
    return entries.length;
  }

  @override
  void dispose() {
    _busy?.cancel();
    _durReq?.cancel();
    super.dispose();
  }
}

Map<String, Object?> _pillPair(
  Map<String, dynamic> x,
  String Function(Object? code) pillNo,
) {
  final c = strings(x['codes']);
  return {'a': c.isNotEmpty ? pillNo(c[0]) : '', 'b': c.length > 1 ? pillNo(c[1]) : ''};
}

class _DurMerge {
  bool enabled = true;
  final Map<String, Map<String, dynamic>> items = {};
  final Map<String, Map<String, dynamic>> errors = {};
  final Set<String> unknown = {};
  final Set<String> partial = {};
  final Set<String> pairs = {};
  final Map<String, Map<String, dynamic>> inter = {};
  final Map<String, Map<String, dynamic>> dups = {};

  /// 'load': unreachable or timed out; 'lookup': an HTTP error or a bad body.
  String? failed;
}

/// failText of `/ui`: message keys for a failed photo request. The server's detail picks the
/// message and is never shown.
List<String> failKeys(FlowRequestError e, String kind) {
  if (e.timeout) return ['e_timeout'];
  final s = e.http;
  final detail = e.detail;
  if (s == null) return ['e_unreachable', 'e_tailscale'];
  if (e.badBody) return ['e_server'];
  if (s == 400) {
    if (RegExp('front_box', caseSensitive: false).hasMatch(detail)) return ['e_bad_box'];
    if (RegExp('thin|narrow', caseSensitive: false).hasMatch(detail)) return ['e_thin_photo'];
    if (RegExp('small|tiny|at least', caseSensitive: false).hasMatch(detail)) {
      return ['e_small_photo'];
    }
    return ['e_bad_photo'];
  }
  if (s == 413) return ['e_too_large'];
  if (s == 422) return [kind == 'sides' ? 'e_no_pill_back' : 'e_no_pill'];
  if (s == 503 || s == 429) return [e.retryAfter != null ? 'e_busy_wait' : 'e_busy'];
  return ['e_server'];
}

Map<String, Object?> failParams(FlowRequestError e) => {'s': e.http, 'n': e.retryAfter};
