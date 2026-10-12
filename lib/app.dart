import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:pillcheck/l10n/app_localizations.dart';

import 'package:pillcheck/screens/history_screen.dart';

import 'package:pillcheck/screens/onboarding_screen.dart';

import 'package:pillcheck/screens/settings_screen.dart';

import 'package:pillcheck/services/locale_prefs.dart';

import 'package:pillcheck/services/onboarding_prefs.dart';

import 'package:pillcheck/state/history_controller.dart';

import 'package:pillcheck/theme/app_theme.dart';

import 'package:pillcheck/flow/flow_controller.dart';

import 'package:pillcheck/flow/flow_screen.dart';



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

/// The partner page `/ui` flow; history and settings open over it.
class _HomeShellState extends State<_HomeShell> {
  final HistoryController _history = HistoryController();
  late final FlowController _flow = FlowController(onHistoryChanged: _history.load);

  @override
  void initState() {
    super.initState();
    _history.load();
  }

  @override
  void dispose() {
    _flow.dispose();
    _history.dispose();
    super.dispose();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(localeController: widget.localeController),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryScreen(controller: _history, onOpenSettings: _openSettings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlowScreen(
      controller: _flow,
      localeController: widget.localeController,
      onOpenHistory: _openHistory,
      onOpenSettings: _openSettings,
    );
  }
}
