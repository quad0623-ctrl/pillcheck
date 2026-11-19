import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/flow/flow_api.dart';
import 'package:pillcheck/flow/flow_controller.dart';
import 'package:pillcheck/flow/flow_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync()) as Map<String, dynamic>;

/// Answers from the live server (API 0.11, 2026-10-01), replayed.
class _FakeApi extends FlowApi {
  _FakeApi() : super(baseUrl: 'http://test');

  Map<String, dynamic> identifyAnswer = _fixture('identify_tied.json');
  Map<String, dynamic>? sidesAnswer;
  FlowRequestError? identifyError;
  final durCalls = <List<String>>[];
  final explainCalls = <(List<String>, String)>[];
  bool explainOn = true;
  final feedbackBodies = <Map<String, dynamic>>[];

  @override
  Future<Map<String, dynamic>> identify(FlowUpload photo, FlowCancelToken cancel) async {
    if (identifyError != null) throw identifyError!;
    return jsonDecode(jsonEncode(identifyAnswer)) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> identifySides(
    FlowUpload front,
    List<num> box,
    FlowUpload back,
    FlowCancelToken cancel,
  ) async =>
      jsonDecode(jsonEncode(sidesAnswer)) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> durCheck(List<String> codes, FlowCancelToken cancel) async {
    durCalls.add(codes);
    return _fixture('dur_two.json');
  }

  /// Shaped like the Oracle server's answer (2026-11-11); off like the Cloud Run 0.11.11 server.
  @override
  Future<Map<String, dynamic>> durExplain(
    List<String> codes,
    String lang,
    FlowCancelToken cancel,
  ) async {
    explainCalls.add((codes, lang));
    if (!explainOn) {
      return {'enabled': false, 'summaries': {}, 'errors': {}, 'fallback': 'fixed_texts'};
    }
    return {
      'enabled': true,
      'summaries': {
        for (final c in codes)
          c: {'text': '$lang plain text of $c', 'provider': 'static'},
      },
      'errors': {},
      'fallback': 'fixed_texts',
      'not_checked': [],
    };
  }

  @override
  Future<void> feedback(Map<String, dynamic> body) async => feedbackBodies.add(body);
}

Future<XFile> _photoFile() async {
  final rec = ui.PictureRecorder();
  ui.Canvas(rec).drawRect(const ui.Rect.fromLTWH(0, 0, 90, 120), ui.Paint());
  final img = await rec.endRecording().toImage(90, 120);
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  return XFile.fromData(png!.buffer.asUint8List(), name: 'photo.png');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('failKeys sorts errors the way /ui does', () {
    expect(failKeys(FlowRequestError(timeout: true), 'identify'), ['e_timeout']);
    expect(failKeys(FlowRequestError(), 'identify'), ['e_unreachable', 'e_tailscale']);
    expect(failKeys(FlowRequestError(http: 422), 'sides'), ['e_no_pill_back']);
    expect(failKeys(FlowRequestError(http: 400, detail: 'image too small'), 'identify'),
        ['e_small_photo']);
    expect(failKeys(FlowRequestError(http: 503, retryAfter: 9), 'identify'), ['e_busy_wait']);
    expect(FlowRequestError(http: 422).canResend, isFalse);
    expect(FlowRequestError(http: 502).canResend, isTrue);
  });

  test('DUR batches: every code looked up, every pair in one request', () {
    final codes = List.generate(12, (i) => 'K-$i');
    final batches = FlowController.durBatches(codes);
    expect(batches.every((b) => b.length <= 10), isTrue);
    for (var a = 0; a < codes.length; a++) {
      for (var b = a + 1; b < codes.length; b++) {
        expect(batches.any((x) => x.contains(codes[a]) && x.contains(codes[b])), isTrue);
      }
    }
    expect(FlowController.durBatches(['A', 'B']), [
      ['A', 'B'],
    ]);
  });

  test('Retry-After seconds are clamped', () {
    expect(retryAfterSeconds('5'), 5);
    expect(retryAfterSeconds('9999'), 600);
    expect(retryAfterSeconds(null), isNull);
  });

  test('every /ui key exists in all five languages', () {
    for (final lang in ['ko', 'ja', 'zh_Hans', 'zh_Hant', 'en']) {
      final t = FlowText.forLocale(switch (lang) {
        'zh_Hans' => const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        'zh_Hant' => const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        _ => Locale(lang),
      });
      expect(t.lang, lang);
      for (final key in ['sub', 'tip2', 's_found', 'dur_inter_partial', 'e_busy_wait', 'a_choose']) {
        expect(t(key), isNot(key), reason: '$lang $key');
      }
      expect(t.plain('임부금기'), isNotNull);
      if (lang != 'en') expect(t.map('col', 'white'), isNot('white'), reason: lang);
    }
    final en = FlowText.forLocale(const Locale('en'));
    expect(en('s_found', {'n': 2, 'c': 1, 'u': 1, 'k': 0}),
        '<b>2 pill(s) found</b>: 1 identified, 1 possible, 0 unknown.');
  });

  testWidgets('photo -> result; a choice looks up DUR and sends one feedback', (tester) async {
    final api = _FakeApi();
    final file = await tester.runAsync(_photoFile);
    final c = FlowController(api: api, picker: (_) async => file);
    await tester.runAsync(c.takePhoto);
    expect(c.view, FlowView.result);
    final r = c.shown!;
    expect(r.pills.single['status'], 'unsure');
    // tied: no drug to look up until the user chooses
    expect(c.durCards, isEmpty);
    expect(c.historyEntries(r), isEmpty);

    await tester.runAsync(() => c.choose(r, 0, 'K-000231'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(api.durCalls.last, ['K-000231']);
    expect(c.durCards[0]?.item?['listed'], isTrue);
    expect(api.feedbackBodies.single['chosen'], 'K-000231');
    expect(api.feedbackBodies.single['candidates'], contains('K-004481'));

    // the same choice again sends nothing
    await tester.runAsync(() => c.choose(r, 0, 'K-000231'));
    expect(api.feedbackBodies, hasLength(1));

    final saved = await tester.runAsync(() => c.saveToHistory(r));
    expect(saved, 1);
    expect(r.historySaved, isTrue);
  });

  testWidgets('plain DUR texts come after the check, only in ko or en', (tester) async {
    final api = _FakeApi();
    final file = await tester.runAsync(_photoFile);
    final c = FlowController(api: api, picker: (_) async => file)..explainLang = 'ko';
    await tester.runAsync(c.takePhoto);
    final r = c.shown!;
    await tester.runAsync(() => c.choose(r, 0, 'K-000231'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    // a record compares its List field by identity, so check the fields one by one
    final call = api.explainCalls.single;
    expect(call.$1, ['K-000231']);
    expect(call.$2, 'ko');
    final card = c.durCards[0]!;
    expect(card.code, 'K-000231');
    expect(c.explainFor(card, 'ko'), 'ko plain text of K-000231');
    // switched to another language after the lookup: the Korean text is not shown
    expect(c.explainFor(card, 'en'), isNull);

    // a server with the feature off: nothing, and the card keeps the fixed texts
    api.explainOn = false;
    await tester.runAsync(() => c.refreshDur(r));
    expect(c.durCards[0]?.item?['listed'], isTrue);
    expect(c.explainFor(c.durCards[0]!, 'ko'), isNull);

    // Japanese or Chinese: not asked
    c.explainLang = null;
    final before = api.explainCalls.length;
    await tester.runAsync(() => c.refreshDur(r));
    expect(api.explainCalls, hasLength(before));
  });

  testWidgets('both sides: the full photo card takes the named drug', (tester) async {
    final api = _FakeApi();
    final sides = _fixture('identify_tied.json');
    final pill = (sides['pills'] as List).first as Map<String, dynamic>;
    pill
      ..['status'] = 'confirmed'
      ..['tied'] = []
      ..['choices'] = []
      ..['reason'] = 'both sides';
    api.sidesAnswer = sides;
    final file = await tester.runAsync(_photoFile);
    final c = FlowController(api: api, picker: (_) async => file);
    await tester.runAsync(c.takePhoto);
    final full = c.shown!;

    await tester.runAsync(() => c.flip(full, 0, gallery: true));
    expect(c.shown!.sides, isTrue);
    expect(c.durCards[0], isNotNull);
    expect(full.pills[0]['_by_sides'], isTrue);
    expect(full.pills[0]['box'], [202, 324, 693, 806]);

    expect(c.handleBack(), isTrue);
    expect(identical(c.shown, full), isTrue);
  });

  testWidgets('a server error offers Try again only when the photo is not the problem', (tester) async {
    final api = _FakeApi()..identifyError = FlowRequestError(http: 422);
    final file = await tester.runAsync(_photoFile);
    final c = FlowController(api: api, picker: (_) async => file);
    await tester.runAsync(c.takePhoto);
    expect(c.view, FlowView.error);
    expect(c.error!.keys, ['e_no_pill']);
    expect(c.error!.again, isNull);
    c.dismissError();
    expect(c.view, FlowView.home);

    api.identifyError = FlowRequestError(http: 503, retryAfter: 3);
    await tester.runAsync(c.takePhoto);
    expect(c.error!.again, isNotNull);
    expect(c.error!.waitS, 3);
  });

  testWidgets('a closed picker changes nothing', (tester) async {
    final c = FlowController(api: _FakeApi(), picker: (_) async => null);
    await tester.runAsync(c.takePhoto);
    expect(c.view, FlowView.home);
  });
}
