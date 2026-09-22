import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pillcheck/config/app_config.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/screens/legal/privacy_policy_screen.dart';
import 'package:pillcheck/screens/onboarding_screen.dart';
import 'package:pillcheck/services/onboarding_prefs.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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

  Future<void> _resetOnboarding(BuildContext context) async {
    await OnboardingPrefs.clearCompleted();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.onboardingResetDone),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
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
          if (kDebugMode)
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
