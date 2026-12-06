import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/apkg_importer.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/deck_cards_page.dart';
import 'package:flashcards/ui/deck_options_page.dart';
import 'package:flashcards/ui/due_label.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:flashcards/ui/practice_sheet.dart';
import 'package:flashcards/ui/regularity_card.dart';
import 'package:flashcards/ui/review_page.dart';
import 'package:flashcards/ui/stats_page.dart';
import 'package:flashcards/version.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final StudyService _study;
  Future<List<DeckSummary>>? _decks;
  Future<Regularity>? _regularity;
  final _expanded = <int>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    _decks ??= _study.home(DateTime.now());
    _regularity ??= _study.regularity(now: DateTime.now());
  }

  Future<void> _reload() async {
    final future = _study.home(DateTime.now());
    final regularity = _study.regularity(now: DateTime.now());
    setState(() {
      _decks = future;
      _regularity = regularity;
    });
    await future;
  }

  Future<void> _setEnabled(DeckRow deck, bool enabled) async {
    await _study.setDeckEnabled(deck.id, enabled: enabled);
    await _reload();
  }

  Future<void> _openOptions(DeckRow deck) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => DeckOptionsPage(deckId: deck.id)),
    );
    if (saved == true) await _reload();
  }

  Future<void> _openCards(DeckRow deck) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            DeckCardsPage(deckId: deck.id, deckName: shortDeckName(deck.name)),
      ),
    );
    await _reload();
  }

  Future<void> _practice(DeckRow deck) async {
    final request = await showPracticeSheet(context);
    if (request == null || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ReviewPage(
          deckId: deck.id,
          deckName: deck.name.replaceAll('::', ' › '),
          practice: request,
        ),
      ),
    );
    await _reload();
  }

  Future<void> _studyDeck(DeckRow deck) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ReviewPage(
          deckId: deck.id,
          deckName: deck.name.replaceAll('::', ' › '),
        ),
      ),
    );
    await _reload();
  }

  Future<void> _deleteDeck(DeckSummary summary, List<DeckSummary> decks) async {
    final name = shortDeckName(summary.deck.name);
    final children = decks
        .where((item) => item.deck.name.startsWith('${summary.deck.name}::'))
        .length;
    final detail = children == 0
        ? 'Supprimer « $name » ? Les cartes seront effacées. Cette action est irréversible.'
        : 'Supprimer « $name » et $children sous-paquet${children > 1 ? 's' : ''} ? Les cartes seront effacées. Cette action est irréversible.';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le paquet'),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _study.deleteDeck(summary.deck.id);
    _expanded.remove(summary.deck.id);
    await _reload();
  }

  void _onDeckAction(
    DeckSummary summary,
    List<DeckSummary> decks,
    String action,
  ) {
    switch (action) {
      case 'options':
        _openOptions(summary.deck);
      case 'practice':
        _practice(summary.deck);
      case 'cards':
        _openCards(summary.deck);
      case 'delete':
        _deleteDeck(summary, decks);
    }
  }

  void _toggleExpanded(int deckId) {
    setState(() {
      if (!_expanded.add(deckId)) _expanded.remove(deckId);
    });
  }

  Future<void> _import() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Importer un paquet Anki',
      type: FileType.custom,
      allowedExtensions: const ['apkg', 'colpkg'],
    );
    final path = picked?.path;
    if (path == null || !mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(child: Text('Import en cours…')),
            ],
          ),
        ),
      ),
    );
    try {
      final library = LibraryScope.of(context);
      final summary = await ApkgImporter(
        db: library.db,
        mediaDir: library.mediaDir,
      ).importFile(File(path));
      if (!mounted) return;
      Navigator.of(context).pop();
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Import terminé : ${summary.cards} carte${summary.cards > 1 ? 's' : ''}.',
          ),
        ),
      );
    } on ImportException catch (error) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } on Object {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ce fichier n\'est pas un paquet Anki lisible.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paquets · $appVersionName'),
        actions: [
          IconButton(
            tooltip: 'Statistiques',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StatsPage()),
              );
            },
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _import,
        icon: const Icon(Icons.file_download),
        label: const Text('Importer'),
      ),
      body: FutureBuilder<List<DeckSummary>>(
        future: _decks,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Impossible de lire les paquets.\n${snapshot.error}'),
            );
          }
          final decks = snapshot.data ?? const <DeckSummary>[];
          final visible = visibleDecks(decks, _expanded);
          if (decks.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.style,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucun paquet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Importez un fichier .apkg ou .colpkg pour commencer.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return Column(
            children: [
              _RegularityBanner(regularity: _regularity),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  itemCount: visible.length,
                  separatorBuilder: (context, index) {
                    final depth = deckDepth(visible[index].deck.name);
                    final nextDepth = index + 1 < visible.length
                        ? deckDepth(visible[index + 1].deck.name)
                        : 0;
                    if (depth > 0 && nextDepth > 0) {
                      return const SizedBox(height: 8);
                    }
                    return const SizedBox(height: 12);
                  },
                  itemBuilder: (context, index) {
                    final summary = visible[index];
                    final deck = summary.deck;
                    final depth = deckDepth(deck.name);
                    final canStudy = deck.enabled && summary.total > 0;
                    final expanded = _expanded.contains(deck.id);
                    final hasChildren = deckHasChildren(decks, deck.name);
                    return Padding(
                      padding: EdgeInsets.only(left: depth * 20),
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          enabled: deck.enabled,
                          leading: hasChildren
                              ? IconButton(
                                  tooltip: expanded ? 'Replier' : 'Déplier',
                                  onPressed: () => _toggleExpanded(deck.id),
                                  icon: Icon(
                                    expanded
                                        ? Icons.expand_more
                                        : Icons.chevron_right,
                                  ),
                                )
                              : null,
                          title: Text(shortDeckName(deck.name)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 6),
                              if (deck.enabled) ...[
                                Text(
                                  studySessionLabel(
                                    news: summary.news,
                                    reviews: summary.reviews,
                                    learning: summary.learning,
                                  ),
                                ),
                                if (summary.dueNews > summary.news ||
                                    summary.dueReviews > summary.reviews) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    waitingLabel(
                                      news: summary.dueNews - summary.news,
                                      reviews:
                                          summary.dueReviews - summary.reviews,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    _CountChip(
                                      label: _countPhrase(
                                        summary.news,
                                        'nouvelle',
                                        'nouvelles',
                                      ),
                                      color: const Color(0xFF1D4ED8),
                                    ),
                                    _CountChip(
                                      label: _countPhrase(
                                        summary.learning,
                                        'en apprentissage',
                                        'en apprentissage',
                                      ),
                                      color: const Color(0xFFC2410C),
                                    ),
                                    _CountChip(
                                      label: _countPhrase(
                                        summary.reviews,
                                        'à revoir',
                                        'à revoir',
                                      ),
                                      color: const Color(0xFF15803D),
                                    ),
                                  ],
                                ),
                              ] else
                                const Text('Désactivé'),
                              const SizedBox(height: 4),
                              Text(
                                '${deck.newPerDay} nouv./jour · ${deck.reviewsPerDay} rév./jour',
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PopupMenuButton<String>(
                                tooltip: 'Actions du paquet',
                                onSelected: (action) =>
                                    _onDeckAction(summary, decks, action),
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'options',
                                    child: Text('Réglages'),
                                  ),
                                  PopupMenuItem(
                                    value: 'practice',
                                    child: Text('Révision ciblée'),
                                  ),
                                  PopupMenuItem(
                                    value: 'cards',
                                    child: Text('Cartes'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Supprimer'),
                                  ),
                                ],
                              ),
                              Switch(
                                value: deck.enabled,
                                onChanged: (value) => _setEnabled(deck, value),
                              ),
                            ],
                          ),
                          onTap: canStudy ? () => _studyDeck(deck) : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RegularityBanner extends StatelessWidget {
  const _RegularityBanner({required this.regularity});

  final Future<Regularity>? regularity;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Regularity>(
      future: regularity,
      builder: (context, snapshot) {
        final value = snapshot.data;
        if (value == null) return const SizedBox(height: 12);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: RegularityCard(
            regularity: value,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StatsPage()),
              );
            },
          ),
        );
      },
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: color),
        ),
      ),
    );
  }
}

String shortDeckName(String name) => name.split('::').last;

int deckDepth(String name) => '::'.allMatches(name).length;

bool deckHasChildren(List<DeckSummary> decks, String name) {
  final prefix = '$name::';
  return decks.any((item) => item.deck.name.startsWith(prefix));
}

List<DeckSummary> visibleDecks(List<DeckSummary> decks, Set<int> expanded) {
  final byName = {for (final deck in decks) deck.deck.name: deck};
  return [
    for (final deck in decks)
      if (_ancestorsExpanded(deck.deck.name, byName, expanded)) deck,
  ];
}

bool _ancestorsExpanded(
  String name,
  Map<String, DeckSummary> byName,
  Set<int> expanded,
) {
  final parts = name.split('::');
  var prefix = parts.first;
  for (var i = 1; i < parts.length; i++) {
    final parent = byName[prefix];
    if (parent == null || !expanded.contains(parent.deck.id)) return false;
    prefix = '$prefix::${parts[i]}';
  }
  return true;
}

String _countPhrase(int count, String singular, String plural) {
  return '$count ${count == 1 ? singular : plural}';
}
