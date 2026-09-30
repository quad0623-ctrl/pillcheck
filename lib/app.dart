import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:pillcheck/l10n/app_localizations.dart';

import 'package:pillcheck/screens/capture_screen.dart';

import 'package:pillcheck/screens/history_screen.dart';

import 'package:pillcheck/screens/onboarding_screen.dart';

import 'package:pillcheck/screens/results_screen.dart';

import 'package:pillcheck/screens/settings_screen.dart';

import 'package:pillcheck/services/locale_prefs.dart';

import 'package:pillcheck/services/onboarding_prefs.dart';

import 'package:pillcheck/state/scan_controller.dart';

import 'package:pillcheck/theme/app_theme.dart';

import 'package:pillcheck/widgets/disclaimer_bar.dart';



class PillCheckApp extends StatelessWidget {

  const PillCheckApp({super.key, required this.localeController});



  final AppLocaleController localeController;



  @override

  Widget build(BuildContext context) {

    return MaterialApp(

      title: 'PillCheck',

      debugShowCheckedModeBanner: false,

      locale: localeController.locale,

      localizationsDelegates: const [

        AppLocalizations.delegate,

        GlobalMaterialLocalizations.delegate,

        GlobalWidgetsLocalizations.delegate,

        GlobalCupertinoLocalizations.delegate,

      ],

      supportedLocales: AppLocalizations.supportedLocales,

      theme: AppTheme.light(),

      home: _AppEntry(localeController: localeController),

    );

  }

}



class _AppEntry extends StatefulWidget {

  const _AppEntry({required this.localeController});



  final AppLocaleController localeController;



  @override

  State<_AppEntry> createState() => _AppEntryState();

}



class _AppEntryState extends State<_AppEntry> {

  bool _loading = true;

  bool _onboardingDone = false;



  @override

  void initState() {

    super.initState();

    _load();

  }



  Future<void> _load() async {

    final done = await OnboardingPrefs.isCompleted();

    if (!mounted) return;

    setState(() {

      _onboardingDone = done;

      _loading = false;

    });

  }



  Future<void> _completeOnboarding() async {

    await OnboardingPrefs.markCompleted();

    if (!mounted) return;

    setState(() => _onboardingDone = true);

  }



  @override

  Widget build(BuildContext context) {

    if (_loading) {

      return const Scaffold(

        body: Center(child: CircularProgressIndicator()),

      );

    }

    if (!_onboardingDone) {

      return OnboardingScreen(onComplete: _completeOnboarding);

    }

    return _HomeShell(localeController: widget.localeController);

  }

}



class _HomeShell extends StatefulWidget {

  const _HomeShell({required this.localeController});



  final AppLocaleController localeController;



  @override

  State<_HomeShell> createState() => _HomeShellState();

}



class _HomeShellState extends State<_HomeShell> {

  int _index = 0;

  late final ScanController _scan;



  @override

  void initState() {

    super.initState();

    _scan = ScanController()..loadHistory();

  }



  @override

  void dispose() {

    _scan.dispose();

    super.dispose();

  }



  void _openSettings() {

    Navigator.of(context).push(

      MaterialPageRoute<void>(

        builder: (_) => SettingsScreen(

          localeController: widget.localeController,

        ),

      ),

    );

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context)!;



    return ListenableBuilder(

      listenable: _scan,

      builder: (context, _) {

        return Scaffold(

          body: Column(

            children: [

              Expanded(

                child: IndexedStack(

                  index: _index,

                  children: [

                    CaptureScreen(

                      scan: _scan,

                      onAnalyzeSuccess: () => setState(() => _index = 1),

                      onOpenSettings: _openSettings,

                    ),

                    ResultsScreen(

                      scan: _scan,

                      onOpenSettings: _openSettings,

                      onViewHistory: () => setState(() => _index = 2),

                    ),

                    HistoryScreen(scan: _scan, onOpenSettings: _openSettings),

                  ],

                ),

              ),

              const DisclaimerBar(),

            ],

          ),

          bottomNavigationBar: NavigationBar(

            selectedIndex: _index,

            onDestinationSelected: (i) {
              if (i != _index) HapticFeedback.selectionClick();
              setState(() => _index = i);
            },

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

    );

  }

}

