import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:flashcards/ui/regularity_card.dart';
import 'package:flashcards/ui/stats_chart.dart';
import 'package:material_ui/material_ui.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  late final StudyService _study;
  int? _deckId;
  Future<StudyStats>? _stats;
  Future<List<DeckSummary>>? _decks;
  Future<Regularity>? _regularity;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    _decks ??= _study.home(DateTime.now());
    _stats ??= _load();
    _regularity ??= _study.regularity(now: DateTime.now());
  }

  Future<StudyStats> _load() =>
      _study.stats(rootDeckId: _deckId, now: DateTime.now());

  void _select(int? deckId) {
    setState(() {
      _deckId = deckId;
      _stats = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: FutureBuilder<List<DeckSummary>>(
        future: _decks,
        builder: (context, decksSnapshot) {
          final decks = decksSnapshot.data ?? const <DeckSummary>[];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FutureBuilder<Regularity>(
                future: _regularity,
                builder: (context, snapshot) {
                  final regularity = snapshot.data;
                  if (regularity == null) return const SizedBox.shrink();
                  return RegularityCard(regularity: regularity, detailed: true);
                },
              ),
              const SizedBox(height: 16),
              DropdownButton<int?>(
                isExpanded: true,
                value: _deckId,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Tous les paquets'),
                  ),
                  for (final deck in decks)
                    DropdownMenuItem<int?>(
                      value: deck.deck.id,
                      child: Text(deck.deck.name.replaceAll('::', ' › ')),
                    ),
                ],
                onChanged: _select,
              ),
              const SizedBox(height: 16),
              FutureBuilder<StudyStats>(
                future: _stats,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError || snapshot.data == null) {
                    return Text(
                      'Impossible de calculer les statistiques.\n${snapshot.error}',
                    );
                  }
                  final stats = snapshot.data!;
                  final rate = stats.successRate;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DailyBarsChart(days: stats.days),
                      const SizedBox(height: 16),
                      _StatTile(
                        'Révisions aujourd\'hui',
                        '${stats.reviewsToday}',
                      ),
                      _StatTile('Encore', '${stats.again}'),
                      _StatTile('Difficile', '${stats.hard}'),
                      _StatTile('Bien', '${stats.good}'),
                      _StatTile('Facile', '${stats.easy}'),
                      _StatTile(
                        'Taux de réussite (30 jours)',
                        rate == null ? '—' : '${(rate * 100).round()} %',
                      ),
                      _StatTile('Dues aujourd\'hui', '${stats.dueToday}'),
                      _StatTile('Dues demain', '${stats.dueTomorrow}'),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
