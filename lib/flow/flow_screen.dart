import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pillcheck/flow/flow_controller.dart';
import 'package:pillcheck/flow/flow_result_view.dart';
import 'package:pillcheck/flow/flow_style.dart';
import 'package:pillcheck/flow/flow_text.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/services/locale_prefs.dart';

typedef _S = FlowStyle;

/// The partner page `/ui` as the app's main screen. History and settings open from the start page.
class FlowScreen extends StatelessWidget {
  const FlowScreen({
    super.key,
    required this.controller,
    this.localeController,
    this.onOpenHistory,
    this.onOpenSettings,
  });

  final FlowController controller;
  final AppLocaleController? localeController;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // the server writes plain DUR texts in Korean and English only
        controller.explainLang = switch (FlowText.of(context).lang) {
          'ko' => 'ko',
          'en' => 'en',
          _ => null,
        };
        final view = controller.view;
        final shown = controller.shown;
        final light = view == FlowView.error || (view == FlowView.result && shown != null);
        final Widget body = switch (view) {
          FlowView.home => _HomeView(
              controller: controller,
              localeController: localeController,
              onOpenHistory: onOpenHistory,
              onOpenSettings: onOpenSettings,
            ),
          FlowView.loading => _LoadingView(controller: controller),
          FlowView.error => _ErrorView(controller: controller),
          FlowView.result => shown == null
              ? const SizedBox.shrink()
              : FlowResultView(controller: controller, result: shown),
        };
        return PopScope(
          canPop: view == FlowView.home,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.handleBack();
          },
          child: Theme(
            data: _S.theme(light ? Brightness.light : Brightness.dark),
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
              child: Scaffold(
                backgroundColor: light ? _S.page : _S.ink,
                body: body,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// #camera-view: title, the four tips, take photo, choose from gallery, language link.
class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.controller,
    this.localeController,
    this.onOpenHistory,
    this.onOpenSettings,
  });

  final FlowController controller;
  final AppLocaleController? localeController;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final t = FlowText.of(context);
    final l10n = AppLocalizations.of(context)!;
    final pad = MediaQuery.paddingOf(context);
    final lang = localeController;
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(22, math.max(28, pad.top + 40), 22, math.max(28, pad.bottom)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('PillCheck', style: _S.style(size: 30, weight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 6),
                        Text(t('sub'), style: _S.style(size: 15, color: _S.sub)),
                        const SizedBox(height: 20),
                        for (final k in ['tip1', 'tip2', 'tip3', 'tip4']) _Tip(t(k)),
                        const SizedBox(height: 26),
                        FlowButton.primary(label: t('take_photo'), onPressed: controller.takePhoto, marginTop: 0),
                        FlowButton.secondary(label: t('choose_photo'), onPressed: controller.choosePhoto),
                        if (lang != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 22),
                            child: Center(
                              child: InkWell(
                                onTap: () => lang.setTag(
                                  t.isEnglish ? LocalePrefs.korean : LocalePrefs.english,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  child: Text(
                                    t('lang_other'),
                                    style: _S.style(size: 14, color: _S.sub).copyWith(
                                      decoration: TextDecoration.underline,
                                      decorationColor: _S.sub,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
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
              ),
            ),
          ),
        ),
        Positioned(
          top: pad.top + 4,
          right: 8,
          child: Row(
            children: [
              if (onOpenHistory != null)
                IconButton(
                  onPressed: onOpenHistory,
                  tooltip: l10n.historyTitle,
                  icon: const Icon(Icons.history, color: _S.sub),
                ),
              if (onOpenSettings != null)
                IconButton(
                  onPressed: onOpenSettings,
                  tooltip: l10n.settingsTitle,
                  icon: const Icon(Icons.settings_outlined, color: _S.sub),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _S.tipLine))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Text('✓', style: _S.style(size: 15, weight: FontWeight.w700, color: _S.check)),
            ),
          ),
          Expanded(
            child: MarkupText(
              text,
              style: _S.style(size: 15, color: _S.tipText),
              bold: _S.style(size: 15, weight: FontWeight.w700, color: _S.tipText),
            ),
          ),
        ],
      ),
    );
  }
}

/// #loading: spinner, "Finding pills…", Cancel.
class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.controller});

  final FlowController controller;

  @override
  Widget build(BuildContext context) {
    final t = FlowText.of(context);
    return ColoredBox(
      color: const Color(0xE60A0A0A),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: _S.check,
                backgroundColor: Color(0x26FFFFFF),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              liveRegion: true,
              child: Opacity(
                opacity: 0.8,
                child: Text(t(controller.loadingKey), style: _S.style(size: 15, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 28),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 160),
              child: OutlinedButton(
                onPressed: controller.cancelBusy,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: _S.outline),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(t('cancel'), style: _S.style(size: 16, weight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// #error-view: the message, "Try again" (with the server's wait) and "Back".
class _ErrorView extends StatefulWidget {
  const _ErrorView({required this.controller});

  final FlowController controller;

  @override
  State<_ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<_ErrorView> {
  Timer? _timer;
  int _left = 0;
  FlowError? _for;

  void _sync() {
    final e = widget.controller.error;
    if (identical(e, _for)) return;
    _for = e;
    _timer?.cancel();
    _left = math.max(0, e?.waitS ?? 0);
    if (e?.again != null && _left > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        setState(() => _left--);
        if (_left <= 0) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final t = FlowText.of(context);
    final e = widget.controller.error;
    final msg = e == null ? '' : e.keys.map((k) => t(k, e.params)).join('\n\n');
    final again = e?.again != null;
    return Container(
      color: _S.page,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Semantics(
                liveRegion: true,
                child: Text(msg, textAlign: TextAlign.center, style: _S.style(size: 16, height: 1.5)),
              ),
            ),
            const SizedBox(height: 24 - 20), // #error-text margin 24; the button adds its own 20
            if (again)
              FlowButton.primary(
                label: _left > 0 ? t('resend_in', {'n': _left}) : t('resend'),
                onPressed: _left > 0 ? null : widget.controller.retryFromError,
                maxWidth: 340,
              ),
            if (again)
              FlowButton.secondary(
                label: t('back'),
                onPressed: widget.controller.dismissError,
                color: _S.text,
                maxWidth: 340,
              )
            else
              FlowButton.primary(label: t('back'), onPressed: widget.controller.dismissError, maxWidth: 340),
          ],
        ),
      ),
    );
  }
}
