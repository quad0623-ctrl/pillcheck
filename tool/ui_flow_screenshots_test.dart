// Screens of the /ui flow as PNGs (tool/ui_flow_out), for comparing with the partner page.
//   flutter test tool/ui_flow_screenshots_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/flow/flow_api.dart';
import 'package:pillcheck/flow/flow_controller.dart';
import 'package:pillcheck/flow/flow_screen.dart';
import 'package:pillcheck/flow/flow_style.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync()) as Map<String, dynamic>;

class _FakeApi extends FlowApi {
  _FakeApi() : super(baseUrl: 'http://test');

  Map<String, dynamic> answer = _fixture('identify_tied.json');
  FlowRequestError? error;
  bool hang = false;

  @override
  Future<Map<String, dynamic>> identify(FlowUpload photo, FlowCancelToken cancel) async {
    if (hang) return Completer<Map<String, dynamic>>().future;
    if (error != null) throw error!;
    return jsonDecode(jsonEncode(answer)) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> durCheck(List<String> codes, FlowCancelToken cancel) async =>
      _fixture('dur_two.json');

  @override
  Future<void> feedback(Map<String, dynamic> body) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({}); // ignore: invalid_use_of_visible_for_testing_member
    Future<ByteData> asData(String path) async =>
        ByteData.view((await File(path).readAsBytes()).buffer);
    await (FontLoader('Noto Sans KR')..addFont(asData('tool/fonts/NotoSansKR-Regular.ttf'))).load();
    await (FontLoader('MaterialIcons')
          ..addFont(asData(r'C:\src\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf')))
        .load();
    FlowStyle.fontFamily = 'Noto Sans KR';
  });

  Widget app(FlowController c, {Locale locale = const Locale('ko')}) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FlowScreen(controller: c, onOpenHistory: () {}, onOpenSettings: () {}),
      );

  Future<void> phone(WidgetTester tester, {double height = 844}) async {
    tester.view.physicalSize = Size(390, height) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> shot(WidgetTester tester, String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('ui_flow_out/$name.png'));

  final photo = XFile('tool/flow_sample_photo.png');

  testWidgets('01 home', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app(FlowController(api: _FakeApi())));
    await tester.pump();
    await shot(tester, '01_home_ko');
  });

  testWidgets('01b home en', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app(FlowController(api: _FakeApi()), locale: const Locale('en')));
    await tester.pump();
    await shot(tester, '01b_home_en');
  });

  testWidgets('02 loading', (tester) async {
    await phone(tester);
    final c = FlowController(api: _FakeApi()..hang = true, picker: (_) async => photo);
    await tester.pumpWidget(app(c));
    await tester.runAsync(() async {
      unawaited(c.takePhoto());
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await shot(tester, '02_loading');
  });

  Future<FlowController> result(WidgetTester tester, {double height = 2200}) async {
    await phone(tester, height: height);
    final c = FlowController(api: _FakeApi(), picker: (_) async => photo);
    await tester.pumpWidget(app(c));
    await tester.runAsync(() async {
      await c.takePhoto();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    return c;
  }

  testWidgets('03 result, three candidates', (tester) async {
    await result(tester);
    await shot(tester, '03_result_tied');
  });

  testWidgets('04 result, chosen + DUR + details open', (tester) async {
    final c = await result(tester, height: 2600);
    await tester.runAsync(() async {
      await c.choose(c.shown!, 0, 'K-000231');
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    await tester.tap(find.textContaining('모델 세부 정보'));
    await tester.pump();
    await shot(tester, '04_result_chosen_dur');
  });

  testWidgets('05 error with wait', (tester) async {
    await phone(tester);
    final api = _FakeApi()..error = FlowRequestError(http: 503, retryAfter: 7);
    final c = FlowController(api: api, picker: (_) async => photo);
    await tester.pumpWidget(app(c));
    await tester.runAsync(c.takePhoto);
    await tester.pump();
    await shot(tester, '05_error_busy');
  });
}
