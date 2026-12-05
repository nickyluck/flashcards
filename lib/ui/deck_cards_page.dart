import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:material_ui/material_ui.dart';

class DeckCardsPage extends StatefulWidget {
  const DeckCardsPage({
    required this.deckId,
    required this.deckName,
    super.key,
  });

  final int deckId;
  final String deckName;

  @override
  State<DeckCardsPage> createState() => _DeckCardsPageState();
}

class _DeckCardsPageState extends State<DeckCardsPage> {
  late final StudyService _study;
  Future<List<DeckNote>>? _notes;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    if (!_started) {
      _started = true;
      _notes = _study.notesForDeck(widget.deckId);
    }
  }

  Future<void> _reload() async {
    final future = _study.notesForDeck(widget.deckId);
    setState(() => _notes = future);
    await future;
  }

  Future<void> _edit(DeckNote note) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => NoteEditPage(note: note)),
    );
    if (saved == true) await _reload();
  }

  Future<void> _delete(DeckNote note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la carte'),
        content: const Text(
          'La note et toutes ses cartes seront effacées. Cette action est irréversible.',
        ),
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
    await _study.deleteNote(note.noteId);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.deckName)),
      body: FutureBuilder<List<DeckNote>>(
        future: _notes,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Impossible de lire les cartes.\n${snapshot.error}'),
            );
          }
          final notes = snapshot.data ?? const <DeckNote>[];
          if (notes.isEmpty) {
            return const Center(child: Text('Aucune carte dans ce paquet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            itemCount: notes.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final note = notes[index];
              return Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  title: Text(
                    note.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_noteSubtitle(note)),
                  trailing: IconButton(
                    tooltip: 'Supprimer',
                    onPressed: () => _delete(note),
                    icon: const Icon(Icons.delete_outline),
                  ),
                  onTap: () => _edit(note),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _noteSubtitle(DeckNote note) {
    final fields =
        '${note.fieldNames.length} champ${note.fieldNames.length > 1 ? 's' : ''}';
    final place = note.deckName.split('::').last;
    if (place == widget.deckName) return fields;
    return '$place · $fields';
  }
}

class NoteEditPage extends StatefulWidget {
  const NoteEditPage({required this.note, super.key});

  final DeckNote note;

  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _NoteEditPageState extends State<NoteEditPage> {
  late final StudyService _study;
  late final List<TextEditingController> _fields;
  var _started = false;
  var _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    if (!_started) {
      _started = true;
      _fields = [
        for (final value in widget.note.fieldValues)
          TextEditingController(text: value),
      ];
    }
  }

  @override
  void dispose() {
    if (_started) {
      for (final controller in _fields) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await _study.saveNoteFields(widget.note.noteId, [
      for (final controller in _fields) controller.text,
    ]);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier la carte'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('Enregistrer'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Text(
            'Le texte est enregistré tel quel, y compris les balises des images.',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _fields.length; i++) ...[
            TextFormField(
              controller: _fields[i],
              minLines: 2,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: i < widget.note.fieldNames.length
                    ? widget.note.fieldNames[i]
                    : 'Champ ${i + 1}',
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
