import 'package:flashcards/data/import/anki_schedule.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/card_surface.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:fsrs_dart/fsrs_dart.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({required this.deckId, required this.deckName, super.key});

  final int deckId;
  final String deckName;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final StudyService _study;
  var _loading = true;
  var _busy = false;
  var _revealed = false;
  Object? _error;
  List<CardContent> _queue = const [];
  FsrsPreview? _preview;
  var _undoReady = false;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _study = StudyService(LibraryScope.of(context).db);
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reload();
      });
    }
  }

  Future<void> _reload({bool keepUndo = false}) async {
    setState(() {
      _loading = true;
      _error = null;
      _revealed = false;
      _preview = null;
      if (!keepUndo) _undoReady = false;
    });
    try {
      final rows = await _study.queue(rootDeckId: widget.deckId, now: DateTime.now());
      final contents = <CardContent>[];
      for (final row in rows) {
        final content = await _study.contentFor(row);
        if (content != null) contents.add(content);
      }
      if (!mounted) return;
      setState(() {
        _queue = contents;
        _loading = false;
        _busy = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
        _busy = false;
      });
    }
  }

  Future<void> _reveal() async {
    final current = _queue.firstOrNull;
    if (current == null || _busy) return;
    setState(() => _busy = true);
    try {
      final preview = await _study.preview(current.card, DateTime.now());
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _revealed = true;
        _busy = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _grade(FsrsRating rating) async {
    final current = _queue.firstOrNull;
    if (current == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _study.answer(current.card, rating, DateTime.now());
      if (!mounted) return;
      setState(() => _undoReady = true);
      await _reload(keepUndo: true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _undo() async {
    if (_busy) return;
    setState(() => _busy = true);
    final undone = await _study.undo();
    if (!mounted) return;
    setState(() => _undoReady = false);
    if (!undone) {
      setState(() => _busy = false);
      return;
    }
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deckName),
        actions: [
          IconButton(
            tooltip: 'Annuler',
            onPressed: _undoReady && !_busy ? _undo : null,
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Text('La révision a échoué.\n$_error'));
    }
    final current = _queue.firstOrNull;
    if (current == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Session terminée',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text('Rien à réviser pour le moment.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Revenir aux paquets'),
              ),
            ],
          ),
        ),
      );
    }
    final library = LibraryScope.of(context);
    final side = _revealed ? current.rendered.answer : current.rendered.question;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${_queue.length} restante${_queue.length > 1 ? 's' : ''}'),
          ),
        ),
        Expanded(
          child: CardSurface(
            html: side.html,
            plain: side.plain,
            sounds: side.sounds,
            css: current.rendered.css,
            webDir: library.webDir,
            mediaDir: library.mediaDir,
            dark: dark,
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: _revealed ? _gradeButtons() : _showButton(),
          ),
        ),
      ],
    );
  }

  Widget _showButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _busy ? null : _reveal,
        child: const Text('Afficher la réponse'),
      ),
    );
  }

  Widget _gradeButtons() {
    final preview = _preview;
    final now = DateTime.now();
    String label(FsrsReviewResult? result) {
      if (result == null) return '';
      return formatDueInterval(now, result.card.due);
    }

    return Row(
      children: [
        _gradeButton('Encore', label(preview?.again), FsrsRating.again, Colors.red.shade700),
        _gradeButton('Difficile', label(preview?.hard), FsrsRating.hard, Colors.orange.shade800),
        _gradeButton('Bien', label(preview?.good), FsrsRating.good, Colors.green.shade700),
        _gradeButton('Facile', label(preview?.easy), FsrsRating.easy, Colors.blue.shade700),
      ],
    );
  }

  Widget _gradeButton(String title, String interval, FsrsRating rating, Color color) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          ),
          onPressed: _busy ? null : () => _grade(rating),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                interval,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
