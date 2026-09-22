import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';

/// In-app privacy policy (Play Console can link to hosted URL or this text).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l10n.privacyPolicyBody, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text(l10n.privacyPolicyUpdated, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
