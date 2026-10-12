import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/dur_models.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/screens/capture_screen.dart';
import 'package:pillcheck/screens/history_screen.dart';
import 'package:pillcheck/screens/onboarding_screen.dart';
import 'package:pillcheck/screens/results_screen.dart';
import 'package:pillcheck/screens/settings_screen.dart';
import 'package:pillcheck/services/locale_prefs.dart';
import 'package:pillcheck/state/history_controller.dart';
import 'package:pillcheck/state/scan_controller.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/widgets/disclaimer_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ko');
    final noto = File('tool/fonts/NotoSansKR-Regular.ttf');
    final icons = File(
      r'C:\src\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
    );
    Future<ByteData> asData(File file) async {
      final bytes = await file.readAsBytes();
      return ByteData.view(Uint8List.fromList(bytes).buffer);
    }

    final notoLoader = FontLoader('Noto Sans KR')..addFont(asData(noto));
    final iconLoader = FontLoader('MaterialIcons')..addFont(asData(icons));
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
      matchesGoldenFile('flow_out/$name.png'),
    );
  }

  Future<void> pumpPhone(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Widget app(Widget home) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: _flowTheme(),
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
                      CaptureScreen(
                        scan: scan,
                        onOpenSettings: () {},
                        assumeServiceOnline: true,
                      ),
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

  testWidgets('01 welcome', (tester) async {
    await pumpPhone(tester, app(OnboardingScreen(onComplete: () {})));
    await shot(tester, '01_onboarding_welcome');
  });

  testWidgets('02 capture tips', (tester) async {
    await pumpPhone(tester, app(OnboardingScreen(onComplete: () {})));
    await tester.tap(find.text('다음'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await shot(tester, '02_onboarding_tips');
  });

  testWidgets('03 legal', (tester) async {
    await pumpPhone(tester, app(OnboardingScreen(onComplete: () {})));
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await shot(tester, '03_onboarding_legal');
  });

  testWidgets('04 capture empty', (tester) async {
    await pumpPhone(tester, shell(ScanController(), 0));
    await shot(tester, '04_capture');
  });

  testWidgets('05 capture photo', (tester) async {
    final scan = ScanController();
    final file = File('tool/flow_sample_photo.png');
    scan.photo = XFile(file.path);
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      await tester.pumpWidget(shell(scan, 0));
      await tester.pump();
      final context = tester.element(find.byType(Image));
      await precacheImage(FileImage(file), context).timeout(
        const Duration(seconds: 5),
      );
    });
    await tester.pump();
    await shot(tester, '05_capture_photo');
  });

  testWidgets('06 identified result', (tester) async {
    final scan = ScanController()
      ..response = IdentifyResponse.fromJson(_identified)
      ..durResponse = DurCheckResponse.fromJson(_durNone);
    await pumpPhone(tester, shell(scan, 1));
    await shot(tester, '06_result_identified');
  });

  testWidgets('07 not recognized', (tester) async {
    final scan = ScanController()
      ..response = IdentifyResponse.fromJson(_notRecognized);
    await pumpPhone(tester, shell(scan, 1));
    await shot(tester, '07_result_not_recognized');
  });

  testWidgets('08 similar choices', (tester) async {
    final scan = ScanController()
      ..response = IdentifyResponse.fromJson(_choices);
    scan.selectedChoiceByPillIndex[0] = 'K-000231';
    await pumpPhone(tester, shell(scan, 1));
    await shot(tester, '08_result_choices');
  });

  testWidgets('09 save dialog', (tester) async {
    final scan = ScanController()
      ..response = IdentifyResponse.fromJson(_identified)
      ..durResponse = DurCheckResponse.fromJson(_durNone);
    await pumpPhone(tester, shell(scan, 1));
    await tester.tap(find.text('참고 기록 저장'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await shot(tester, '09_save_dialog');
  });

  testWidgets('10 history', (tester) async {
    final scan = ScanController()
      ..history = [
        HistoryEntry(
          id: 'h1',
          confirmedAt: DateTime(2026, 9, 29, 11, 40),
          kCode: 'K-000231',
          name: '인데놀정 10mg',
          nameKo: '인데놀정 10mg',
          nameEn: 'Indenol Tab. 10mg',
        ),
      ];
    await pumpPhone(tester, shell(scan, 2));
    await shot(tester, '10_history');
  });

  testWidgets('11 history detail', (tester) async {
    final scan = ScanController()
      ..history = [
        HistoryEntry(
          id: 'h1',
          confirmedAt: DateTime(2026, 9, 29, 11, 40),
          kCode: 'K-000231',
          name: '인데놀정 10mg',
          nameKo: '인데놀정 10mg',
          nameEn: 'Indenol Tab. 10mg',
        ),
      ];
    await pumpPhone(tester, shell(scan, 2));
    await tester.tap(find.text('인데놀정 10mg'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await shot(tester, '11_history_detail');
  });

  testWidgets('12 settings', (tester) async {
    await pumpPhone(
      tester,
      app(
        SettingsScreen(
          localeController: AppLocaleController(),
          healthOverride: Future<bool>.value(true),
          showDebugTools: false,
        ),
      ),
    );
    await shot(tester, '12_settings');
  });
}

ThemeData _flowTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.accent,
    onPrimary: Colors.white,
    secondary: AppColors.accentBright,
    onSecondary: Colors.black,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.warningInk,
    onError: Colors.black,
    outline: AppColors.line,
    onSurfaceVariant: AppColors.muted,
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
      height: 1.3,
    ),
    titleLarge: noto(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.3,
    ),
    titleMedium: noto(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
      height: 1.35,
    ),
    titleSmall: noto(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
      height: 1.35,
    ),
    bodyLarge: noto(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
      height: 1.45,
    ),
    bodyMedium: noto(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
      height: 1.45,
    ),
    labelLarge: noto(fontSize: 16, fontWeight: FontWeight.w600),
    bodySmall: noto(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
      height: 1.4,
    ),
  );
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      centerTitle: false,
      titleTextStyle: textTheme.titleMedium,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      indicatorColor: AppColors.accentSoft,
      height: 64,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return noto(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? AppColors.accentBright : AppColors.muted,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: AppColors.outlineButton),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        minimumSize: const Size(64, 48),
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

const _identified = {
  'n_pills': 1,
  'pills': [
    {
      'id': 'p0',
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
    },
  ],
};

const _durNone = {
  'enabled': true,
  'items': {
    'K-000231': {
      'code': 'K-000231',
      'listed': false,
      'name_ko': '인데놀정 10mg',
    },
  },
};

const _notRecognized = {
  'n_pills': 1,
  'pills': [
    {
      'id': 'p0',
      'status': 'unknown',
      'message_key': 'not_recognized',
      'drug': null,
      'choices': [],
    },
  ],
};

const _choices = {
  'n_pills': 1,
  'pills': [
    {
      'id': 'p0',
      'status': 'unsure',
      'message_key': 'unsure',
      'drug': null,
      'imprint': {'text': 'DK'},
      'choices': ['K-004481', 'K-000231', 'K-010305'],
      'candidates': [
        {
          'code': 'K-004481',
          'name_ko': '동광에날라프릴정 10mg',
          'name_en': 'Enalapril Tab. 10mg Dongkwang',
        },
        {
          'code': 'K-000231',
          'name_ko': '인데놀정 10mg',
          'name_en': 'Indenol Tab. 10mg',
        },
        {
          'code': 'K-010305',
          'name_ko': '훼라민큐정 84mg/PTP',
          'name_en': 'Feramine-Q Tab.',
        },
      ],
    },
  ],
};
