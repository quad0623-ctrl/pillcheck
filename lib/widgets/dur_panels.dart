import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/models/dur_models.dart';
import 'package:pillcheck/theme/app_colors.dart';
import 'package:pillcheck/utils/dur_plain_text.dart';
import 'package:url_launcher/url_launcher.dart';

class DurSummaryBanners extends StatelessWidget {
  const DurSummaryBanners({super.key, required this.dur});

  final DurCheckResponse dur;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final children = <Widget>[];

    if (dur.unknownCodes.isNotEmpty) {
      children.add(
        _Banner(
          color: AppColors.warningBg,
          ink: AppColors.warningInk,
          title: l10n.durUnknownCodesTitle,
          body: l10n.durUnknownCodesBody(dur.unknownCodes.join(', ')),
        ),
      );
    }
    for (final inter in dur.interactions) {
      children.add(
        _Banner(
          color: AppColors.warningBg,
          ink: AppColors.warningInk,
          title: l10n.durInteractionTitle,
          body: l10n.durInteractionBody(
            inter.ingredient,
            inter.withIngredient,
          ),
          detail: inter.detail.trim(),
        ),
      );
    }
    for (final dup in dur.duplicates) {
      children.add(
        _Banner(
          color: const Color(0xFF3A3018),
          ink: const Color(0xFFF3D48A),
          title: l10n.durDuplicateTitle,
          body: l10n.durDuplicateBody(
            dup.group.isNotEmpty ? dup.group : dup.codes.join(', '),
          ),
        ),
      );
    }

    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.color,
    required this.ink,
    required this.title,
    required this.body,
    this.detail,
  });

  final Color color;
  final Color ink;
  final String title;
  final String body;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ink.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(body, style: TextStyle(color: ink)),
          if (detail != null && detail!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              detail!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ink),
            ),
          ],
        ],
      ),
    );
  }
}

class DurItemPanel extends StatelessWidget {
  const DurItemPanel({super.key, required this.item});

  final DurItem item;

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.linkOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (item.error != null && item.error!.isNotEmpty) {
      return Text(item.error!, style: theme.textTheme.bodySmall);
    }

    if (!item.listed) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          l10n.durListedFalse,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final children = <Widget>[];

    if (item.resolvedBy == 'same_ingredient' &&
        (item.proxyName ?? '').isNotEmpty) {
      children.add(
        Text(
          l10n.durSameIngredientProxy(item.proxyName!),
          style: theme.textTheme.bodySmall,
        ),
      );
    }

    if (item.tabooPartners.isNotEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            l10n.durTabooTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
      children.add(
        Text(l10n.durTabooBody, style: theme.textTheme.bodySmall),
      );
      for (final partner in item.tabooPartners) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('• ${partner.ingredient}'),
          ),
        );
        if (partner.detail.isNotEmpty) {
          children.add(
            Text(
              partner.detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
      }
    }

    for (final w in item.warnings) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                durWarningTypeTitle(l10n, w.type),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                durPlainWarning(
                  l10n,
                  w.type,
                  ingredient: w.ingredient,
                  group: w.group,
                ),
              ),
              if (w.detail != null && w.detail!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${l10n.durMfdsOriginal}: ${w.detail!.trim()}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final product = item.product;
    if (product != null && product.itemSeq.isNotEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(l10n.durProductInfoTitle,
              style: theme.textTheme.titleSmall),
        ),
      );
      if (product.name.isNotEmpty) {
        children.add(_row(l10n.durProductName, product.name, theme));
      }
      if (product.company.isNotEmpty) {
        children.add(_row(l10n.durCompany, product.company, theme));
      }
      if (product.otc.isNotEmpty) {
        children.add(_row(l10n.durOtcType, product.otc, theme));
      }
      if (product.className.isNotEmpty) {
        children.add(_row(l10n.durDrugClass, product.className, theme));
      }
      if (product.chart.isNotEmpty) {
        children.add(_row(l10n.durAppearance, product.chart, theme));
      }
      if (product.ingredients.isNotEmpty) {
        final ingText = product.ingredients
            .map((i) {
              final amt = [i.amount, i.unit].where((s) => s.isNotEmpty).join('');
              return amt.isEmpty ? i.name : '${i.name} $amt';
            })
            .join('; ');
        children.add(_row(l10n.durIngredients, ingText, theme));
      }
      if (product.storage.isNotEmpty) {
        children.add(_row(l10n.durStorage, product.storage, theme));
      }
      children.add(const SizedBox(height: 8));
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (product.docs.efficacy != null)
            OutlinedButton(
              onPressed: () => _openUrl(context, product.docs.efficacy!),
              child: Text(l10n.durDocEfficacy),
            ),
          if (product.docs.usage != null)
            OutlinedButton(
              onPressed: () => _openUrl(context, product.docs.usage!),
              child: Text(l10n.durDocUsage),
            ),
          if (product.docs.caution != null)
            OutlinedButton(
              onPressed: () => _openUrl(context, product.docs.caution!),
              child: Text(l10n.durDocCaution),
            ),
          OutlinedButton(
            onPressed: () => _openUrl(context, product.mfdsDetailUrl),
            child: Text(l10n.durMfdsDetail),
          ),
        ],
      );
    }

    if (children.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _row(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodySmall,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
