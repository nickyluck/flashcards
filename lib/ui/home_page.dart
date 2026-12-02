import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flashcards/data/import/apkg_importer.dart';
import 'package:flashcards/review/study_service.dart';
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
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
            itemCount: decks.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final summary = decks[index];
              final title = summary.deck.name.replaceAll('::', ' › ');
              return ListTile(
                title: Text(title),
                subtitle: Text(
                  '${summary.news} nouvelles · ${summary.learning} en apprentissage · ${summary.reviews} à revoir',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: summary.total == 0
                    ? null
                    : () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReviewPage(
                              deckId: summary.deck.id,
                              deckName: title,
                            ),
                          ),
                        );
                        await _reload();
                      },
              );
            },
          );
        },
      ),
    );
  }
}
