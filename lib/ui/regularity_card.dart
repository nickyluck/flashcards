import 'package:flashcards/review/study_service.dart';
import 'package:material_ui/material_ui.dart';

class RegularityCard extends StatelessWidget {
  const RegularityCard({
    required this.regularity,
    this.detailed = false,
    this.onTap,
    super.key,
  });

  final Regularity regularity;
  final bool detailed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final streak = regularity.streak;
    final streakLabel = streak == 0
        ? 'Aucune série'
        : streak == 1
        ? '1 jour d\'affilée'
        : '$streak jours d\'affilée';
    final today = regularity.studiedToday
        ? 'Aujourd\'hui est compté'
        : streak > 0
        ? 'Révisez aujourd\'hui pour garder la série'
        : 'Révisez pour lancer la série';
    final best = regularity.bestStreak;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Metric(label: 'Série en cours', value: streakLabel),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'Régularité',
                      value: '${regularity.score}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(today),
              if (detailed) ...[
                const SizedBox(height: 8),
                Text(
                  'Record : $best jour${best > 1 ? 's' : ''} · ${regularity.workedDays} jour${regularity.workedDays > 1 ? 's' : ''} travaillé${regularity.workedDays > 1 ? 's' : ''}',
                ),
                const SizedBox(height: 8),
                Text(
                  regularityRules(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String regularityRules() {
  String points(int count) => count == 1 ? '1 point' : '$count points';
  return 'Chaque jour révisé ajoute ${points(regularityDailyGain)}. '
      'Tous les $regularityBonusEvery jours d\'affilée, ${points(regularityBonus)} de bonus s\'ajoutent. '
      'Le premier jour manqué retire 1 point, le suivant 2, puis 3, et ainsi de suite. '
      'Le score ne descend pas sous 0. La journée en cours n\'est pas comptée comme manquée.';
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}
