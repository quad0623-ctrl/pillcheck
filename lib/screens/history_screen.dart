import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/state/scan_controller.dart';
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.scan});

  final ScanController scan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = scan.history;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: entries.isEmpty
          ? Center(child: Text(l10n.historyEmpty))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final e = entries[index];
                final time = DateFormat.yMd(
                  Localizations.localeOf(context).toString(),
                ).add_Hm().format(e.confirmedAt);
                return Card(
                  child: ListTile(
                    title: Text(e.name),
                    subtitle: Text('${e.kCode} · $time'),
                    trailing: e.score != null
                        ? Text('${(e.score! * 100).round()}%')
                        : null,
                  ),
                );
              },
            ),
    );
  }
}
