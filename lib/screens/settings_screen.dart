import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pillcheck/config/app_config.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/screens/legal/privacy_policy_screen.dart';
import 'package:pillcheck/screens/onboarding_screen.dart';
import 'package:pillcheck/services/locale_prefs.dart';
import 'package:pillcheck/services/onboarding_prefs.dart';
import 'package:pillcheck/services/pillcheck_api.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.localeController,
    this.healthOverride,
    this.showDebugTools,
  });

  final AppLocaleController? localeController;

  /// When set, the service row uses this result instead of calling the server.
  final Future<bool>? healthOverride;

  /// Release builds hide debug tools. Tests can force the release layout.
  final bool? showDebugTools;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final PillCheckApi _api;
  late Future<bool> _health;

  @override
  void initState() {
    super.initState();
    _api = PillCheckApi();
    _health = widget.healthOverride ?? _api.checkHealth();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  void _retryHealth() {
    setState(() => _health = _api.checkHealth());
  }

  Future<void> _openPrivacy(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final url = AppConfig.privacyPolicyUrl;
    if (url.isNotEmpty) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrivacyPolicyScreen(title: l10n.privacyPolicy),
      ),
    );
  }

  Future<void> _replayOnboarding(BuildContext context) async {
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => OnboardingScreen(
          onComplete: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _showDemoFlow(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.demoFlowTitle),
        content: SingleChildScrollView(
          child: Text(l10n.demoFlowBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.galleryFrameHintDismiss),
          ),
        ],
      ),
    );
  }

  Future<void> _resetOnboarding(BuildContext context) async {
    await OnboardingPrefs.clearCompleted();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.onboardingResetDone),
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, String tag) {
    return switch (tag) {
      LocalePrefs.system => l10n.languageSystem,
      LocalePrefs.korean => l10n.languageKorean,
      LocalePrefs.english => l10n.languageEnglish,
      LocalePrefs.japanese => l10n.languageJapanese,
      LocalePrefs.chineseSimplified => l10n.languageChineseSimplified,
      LocalePrefs.chineseTraditional => l10n.languageChineseTraditional,
      _ => l10n.languageSystem,
    };
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final controller = widget.localeController;
    if (controller == null) return;
    final l10n = AppLocalizations.of(context)!;
    final options = [
      LocalePrefs.system,
      LocalePrefs.korean,
      LocalePrefs.english,
      LocalePrefs.japanese,
      LocalePrefs.chineseSimplified,
      LocalePrefs.chineseTraditional,
    ];
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.settingsLanguage,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
              ),
              for (final tag in options)
                ListTile(
                  title: Text(_languageLabel(l10n, tag)),
                  trailing: controller.tag == tag
                      ? Icon(
                          Icons.check,
                          color: Theme.of(sheetContext).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(sheetContext, tag),
                ),
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    await controller.setTag(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          FutureBuilder<bool>(
            future: _health,
            builder: (context, snapshot) {
              final checking = snapshot.connectionState != ConnectionState.done;
              final online = snapshot.data == true;
              return ListTile(
                leading: Icon(
                  checking
                      ? Icons.sync
                      : online
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                ),
                title: Text(l10n.serviceStatus),
                subtitle: Text(
                  checking
                      ? l10n.serviceChecking
                      : online
                          ? l10n.serviceOnline
                          : l10n.serviceOffline,
                ),
                trailing: checking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        onPressed: _retryHealth,
                        tooltip: l10n.retryAction,
                        icon: const Icon(Icons.refresh),
                      ),
              );
            },
          ),
          const Divider(height: 1),
          if (widget.localeController != null)
            ListTile(
              leading: const Icon(Icons.language_outlined),
              title: Text(l10n.settingsLanguage),
              subtitle: Text(_languageLabel(l10n, widget.localeController!.tag)),
              onTap: () => _pickLanguage(context),
            ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            subtitle: Text(l10n.privacyPolicySubtitle),
            onTap: () => _openPrivacy(context),
          ),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(l10n.contactSupport),
            subtitle: Text(AppConfig.supportEmail),
            onTap: () {
              launchUrl(Uri.parse('mailto:${AppConfig.supportEmail}'));
            },
          ),
          ListTile(
            leading: const Icon(Icons.replay_outlined),
            title: Text(l10n.replayOnboarding),
            onTap: () => _replayOnboarding(context),
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: Text(l10n.demoFlowTitle),
            subtitle: Text(l10n.demoFlowSubtitle),
            onTap: () => _showDemoFlow(context),
          ),
          if (widget.showDebugTools ?? kDebugMode)
            ListTile(
              leading: const Icon(Icons.refresh),
              title: Text(l10n.resetOnboardingFlag),
              onTap: () => _resetOnboarding(context),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(
              l10n.aboutDisclaimer,
              style: theme.textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.coDevelopedBy,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.copyrightNotice,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
