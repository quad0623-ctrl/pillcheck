import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/state/history_controller.dart';
import 'package:pillcheck/utils/ui_language.dart';
import 'package:pillcheck/widgets/official_drug_photo.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller, this.onOpenSettings});

  final HistoryController controller;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = controller.history;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          if (entries.isNotEmpty)
            IconButton(
              onPressed: () => _confirmClear(context),
              tooltip: l10n.clearHistory,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          if (onOpenSettings != null)
            IconButton(
              onPressed: onOpenSettings,
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
            ),
        ],
      ),
      body: entries.isEmpty
          ? Center(child: Text(l10n.historyEmpty))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final e = entries[index];
                final displayName = e.displayNameFor(
                  drugNameLanguageCode(Localizations.localeOf(context)),
                );
                final time = DateFormat.yMd(
                  Localizations.localeOf(context).toString(),
                ).add_Hm().format(e.confirmedAt);
                return Dismissible(
                  key: ValueKey(e.id),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _confirmDelete(context),
                  onDismissed: (_) async {
                    await controller.remove(e.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.historyDeleted),
                        action: SnackBarAction(
                          label: l10n.undoAction,
                          onPressed: () => controller.restore(e),
                        ),
                      ),
                    );
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  child: Card(
                    child: ListTile(
                      title: Text(displayName),
                      subtitle: Text('${e.kCode} · $time'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          _showDetails(context, e, displayName, time),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.deleteHistoryTitle),
            content: Text(l10n.deleteHistoryBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancelAction),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.deleteAction),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _confirmClear(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearHistoryTitle),
        content: Text(l10n.clearHistoryBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.clearHistory),
          ),
        ],
      ),
    );
    if (clear == true) await controller.clear();
  }

  void _showDetails(
    BuildContext context,
    HistoryEntry entry,
    String displayName,
    String formattedTime,
  ) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                displayName,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _DetailRow(label: l10n.historyCode, value: entry.kCode),
              _DetailRow(label: l10n.historySavedAt, value: formattedTime),
              if (entry.kCode.startsWith('N-')) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.nationalListTitle,
                  style: Theme.of(sheetContext).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(l10n.nationalListBody),
              ],
              const SizedBox(height: 12),
              OfficialDrugPhoto(code: entry.kCode),
              const SizedBox(height: 16),
              Text(
                l10n.historyReferenceNotice,
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}
