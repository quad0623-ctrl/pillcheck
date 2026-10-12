import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/screens/capture_screen.dart';
import 'package:pillcheck/screens/history_screen.dart';
import 'package:pillcheck/screens/onboarding_screen.dart';
import 'package:pillcheck/screens/results_screen.dart';
import 'package:pillcheck/screens/settings_screen.dart';
import 'package:pillcheck/state/history_controller.dart';
import 'package:pillcheck/state/scan_controller.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/widgets/disclaimer_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final noto = File('tool/fonts/NotoSansKR-Regular.ttf');
    final icons = File(
      r'C:\src\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
    );
    Future<ByteData> asData(File file) async {
      final bytes = await file.readAsBytes();
      return ByteData.view(Uint8List.fromList(bytes).buffer);
    }

    final notoLoader = FontLoader('Noto Sans KR')
      ..addFont(asData(noto));
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(asData(icons));
    await notoLoader.load();
    await iconLoader.load();
    const channel = MethodChannel('plugins.flutter.io/image_picker');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);
  });

  const size = Size(390, 844);

  Future<void> shot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('booklet_out/$name.png'),
    );
  }

  Future<void> pumpPhone(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(home);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  Widget app(Widget home) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: _bookletTheme(),
      home: home,
    );
  }

  Widget shell(ScanController scan, int index) {
    return app(
      ListenableBuilder(
        listenable: scan,
        builder: (context, _) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: IndexedStack(
                    index: index,
                    children: [
                      CaptureScreen(scan: scan, onOpenSettings: () {}),
                      ResultsScreen(scan: scan, onOpenSettings: () {}),
                      HistoryScreen(controller: HistoryController()..history = scan.history, onOpenSettings: () {}),
                    ],
                  ),
                ),
                const DisclaimerBar(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: l10n.captureTitle,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.fact_check_outlined),
                  label: l10n.resultsTitle,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.history),
                  label: l10n.historyTitle,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  testWidgets('onboarding welcome', (tester) async {
    await pumpPhone(
      tester,
      app(OnboardingScreen(onComplete: () {})),
    );
    await shot(tester, '01_onboarding_welcome');
  });

  testWidgets('onboarding capture tips', (tester) async {
    await pumpPhone(
      tester,
      app(OnboardingScreen(onComplete: () {})),
    );
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await shot(tester, '02_onboarding_capture');
  });

  testWidgets('onboarding legal', (tester) async {
    await pumpPhone(
      tester,
      app(OnboardingScreen(onComplete: () {})),
    );
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await shot(tester, '03_onboarding_legal');
  });

  testWidgets('capture', (tester) async {
    final scan = ScanController();
    await pumpPhone(tester, shell(scan, 0));
    await shot(tester, '04_capture');
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    await shot(tester, '04b_capture_actions');
  });

  testWidgets('results from home-photo response', (tester) async {
    final scan = ScanController();
    scan.response = IdentifyResponse.fromJson(_homePhotoResponse);
    await pumpPhone(tester, shell(scan, 1));
    await shot(tester, '05_results_top');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await shot(tester, '06_results_scrolled');
  });

  testWidgets('history', (tester) async {
    final scan = ScanController();
    scan.history = [
      HistoryEntry(
        id: 'h1',
        confirmedAt: DateTime(2026, 9, 27, 13, 5),
        kCode: 'K-000231',
        name: '인데놀정 10mg',
        nameKo: '인데놀정 10mg',
        nameEn: 'Indenol Tab. 10mg',
      ),
    ];
    await pumpPhone(tester, shell(scan, 2));
    await shot(tester, '07_history');
  });

  testWidgets('settings', (tester) async {
    await pumpPhone(tester, app(const SettingsScreen()));
    await shot(tester, '08_settings');
  });
}

ThemeData _bookletTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.accent,
    onPrimary: Colors.white,
    secondary: AppColors.accent,
    onSecondary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.warningInk,
    onError: Colors.white,
    outline: AppColors.line,
  );
  TextStyle noto({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Noto Sans KR',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Noto Sans KR',
  );
  final textTheme = base.textTheme.copyWith(
    headlineMedium: noto(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    ),
    titleMedium: noto(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    bodyLarge: noto(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
      height: 1.5,
    ),
    bodyMedium: noto(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.muted,
      height: 1.45,
    ),
    labelLarge: noto(fontSize: 15, fontWeight: FontWeight.w600),
    bodySmall: noto(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.muted,
      height: 1.4,
    ),
  );
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      centerTitle: false,
      titleTextStyle: textTheme.titleMedium,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.accentSoft,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return noto(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? AppColors.accent : AppColors.muted,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      margin: EdgeInsets.zero,
    ),
  );
}

const _homePhotoResponse = {
  'n_pills': 4,
  'pills': [
    {
      'id': 'p0',
      'status': 'unknown',
      'message_key': 'outside_catalog',
      'message_params': {'text': 'ALP'},
      'drug': null,
      'choices': [],
      'imprint': {'text': 'ALP'},
      'quality_hint_codes': ['small'],
    },
    {
      'id': 'p1',
      'status': 'unknown',
      'message_key': 'not_recognized',
      'drug': null,
      'choices': [],
      'quality_hint_codes': <String>[],
    },
    {
      'id': 'p2',
      'status': 'unknown',
      'message_key': 'not_recognized',
      'drug': null,
      'choices': [],
      'quality_hint_codes': ['small'],
    },
    {
      'id': 'p3',
      'status': 'confirmed',
      'message_key': 'confirmed',
      'drug': {
        'code': 'K-000231',
        'name_ko': '인데놀정 10mg',
        'name_en': 'Indenol Tab. 10mg',
        'shape': '원형',
        'color1': '하양',
      },
      'choices': [],
      'imprint': {'text': 'DK'},
      'quality_hint_codes': ['small'],
    },
  ],
};
