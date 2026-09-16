import 'package:flutter/material.dart';
import 'package:pillcheck/l10n/app_localizations.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.resultsTitle)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.resultsMock),
            const SizedBox(height: 16),
            _CandidateTile(rank: 1, name: '훼스탈플러스정', code: 'K-007024', score: 0.70),
            _CandidateTile(rank: 2, name: '…', code: 'K-019553', score: 0.18),
            _CandidateTile(rank: 3, name: '…', code: 'K-004378', score: 0.06),
            const Spacer(),
            Text(
              l10n.disclaimer,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.rank,
    required this.name,
    required this.code,
    required this.score,
  });

  final int rank;
  final String name;
  final String code;
  final double score;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Text('$rank')),
        title: Text(name),
        subtitle: Text(code),
        trailing: Text('${(score * 100).round()}%'),
        onTap: () {},
      ),
    );
  }
}
