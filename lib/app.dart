import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/screens/capture_screen.dart';
import 'package:pillcheck/screens/history_screen.dart';
import 'package:pillcheck/screens/results_screen.dart';

class PillCheckApp extends StatelessWidget {
  const PillCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PillCheck',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F4D4A),
          brightness: Brightness.light,
          surface: const Color(0xFFFFFCF6),
        ),
        useMaterial3: true,
      ),
      home: const _HomeShell(),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _index = 0;

  static const _screens = [
    CaptureScreen(),
    ResultsScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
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
  }
}
