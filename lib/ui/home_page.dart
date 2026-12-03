import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/apkg_importer.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/deck_options_page.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:flashcards/ui/review_page.dart';
import 'package:flashcards/ui/stats_page.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final StudyService _study;
  Future<List<DeckSummary>>? _decks;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    _decks ??= _study.home(DateTime.now());
  }

  Future<void> _reload() async {
    final future = _study.home(DateTime.now());
    setState(() {
      _decks = future;
    });
    await future;
  }

  Future<void> _setEnabled(DeckRow deck, bool enabled) async {
    await _study.setDeckEnabled(deck.id, enabled: enabled);
    await _reload();
  }

  Future<void> _openOptions(DeckRow deck) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DeckOptionsPage(deckId: deck.id),
      ),
    );
    if (saved == true) await _reload();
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } on Object {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ce fichier n\'est pas un paquet Anki lisible.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paquets'),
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
            return Center(child: Text('Impossible de lire les paquets.\n${snapshot.error}'));
          }
          final decks = snapshot.data ?? const [];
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
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            itemCount: decks.length,
            separatorBuilder: (context, index) {
              final depth = deckDepth(decks[index].deck.name);
              final nextDepth = index + 1 < decks.length
                  ? deckDepth(decks[index + 1].deck.name)
                  : 0;
              if (depth > 0 && nextDepth > 0) return const SizedBox(height: 8);
              return const SizedBox(height: 12);
            },
            itemBuilder: (context, index) {
              final summary = decks[index];
              final deck = summary.deck;
              final depth = deckDepth(deck.name);
              final title = deck.name.replaceAll('::', ' › ');
              final canStudy = deck.enabled && summary.total > 0;
              return Padding(
                padding: EdgeInsets.only(left: depth * 20),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    enabled: deck.enabled,
                    title: Text(shortDeckName(deck.name)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        if (deck.enabled)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _CountChip(
                                label: _countPhrase(summary.news, 'nouvelle', 'nouvelles'),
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
                                label: _countPhrase(summary.reviews, 'à revoir', 'à revoir'),
                                color: const Color(0xFF15803D),
                              ),
                            ],
                          )
                        else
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
                        IconButton(
                          tooltip: 'Réglages',
                          onPressed: () => _openOptions(deck),
                          icon: const Icon(Icons.tune),
                        ),
                        Switch(
                          value: deck.enabled,
                          onChanged: (value) => _setEnabled(deck, value),
                        ),
                      ],
                    ),
                    onTap: canStudy
                        ? () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ReviewPage(
                                  deckId: deck.id,
                                  deckName: title,
                                ),
                              ),
                            );
                            await _reload();
                          }
                        : null,
                  ),
                ),
              );
            },
          );
        },
      ),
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
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
        ),
      ),
    );
  }
}

String shortDeckName(String name) => name.split('::').last;

int deckDepth(String name) => '::'.allMatches(name).length;

String _countPhrase(int count, String singular, String plural) {
  return '$count ${count == 1 ? singular : plural}';
}
