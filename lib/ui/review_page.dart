import 'package:flashcards/data/import/anki_schedule.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/card_surface.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:fsrs_dart/fsrs_dart.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({
    required this.deckId,
    required this.deckName,
    this.practice,
    super.key,
  });

  final int deckId;
  final String deckName;
  final PracticeRequest? practice;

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
  DueCounts? _due;
  CardContent? _undoCard;
  var _undoReady = false;
  var _started = false;
  final _repeatIds = <int>[];
  _RepeatUndo? _repeatUndo;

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
    final practice = widget.practice;
    setState(() {
      _loading = true;
      _error = null;
      _revealed = false;
      _preview = null;
      if (!keepUndo) {
        _undoReady = false;
        _undoCard = null;
      }
    });
    try {
      final now = DateTime.now();
      final due = await _study.dueCounts(rootDeckId: widget.deckId, now: now);
      final rows = practice == null
          ? await _study.queue(rootDeckId: widget.deckId, now: now)
          : await _study.practiceQueue(
              rootDeckId: widget.deckId,
              now: now,
              source: practice.source,
              limit: practice.limit,
            );
      final contents = <CardContent>[];
      for (final row in rows) {
        final content = await _study.contentFor(row);
        if (content != null) contents.add(content);
      }
      final repeated = <int, CardContent>{};
      if (practice == null) {
        for (final id in _repeatIds) {
          if (contents.any((item) => item.card.id == id)) continue;
          final content = await _study.contentById(id);
          if (content != null) repeated[id] = content;
        }
        final alive = [
          for (final id in _repeatIds)
            if (contents.any((item) => item.card.id == id) ||
                repeated.containsKey(id))
              id,
        ];
        _repeatIds
          ..clear()
          ..addAll(alive);
      }
      if (!mounted) return;
      setState(() {
        _queue = practice == null
            ? appendSessionRepeats(
                scheduled: contents,
                repeatIds: _repeatIds,
                idOf: (item) => item.card.id,
                available: repeated,
              )
            : contents;
        _due = due;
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
      final practice = widget.practice;
      final now = DateTime.now();
      final repeat = repeatsInSession(rating);
      if (practice == null) {
        final wasRepeating = _repeatIds.contains(current.card.id);
        await _study.answer(current.card, rating, now);
        if (!mounted) return;
        if (repeat) {
          _repeatIds.remove(current.card.id);
          _repeatIds.add(current.card.id);
        } else {
          _repeatIds.remove(current.card.id);
        }
        _repeatUndo = _RepeatUndo(
          cardId: current.card.id,
          wasRepeating: wasRepeating,
          rating: rating,
        );
        setState(() => _undoReady = true);
        await _reload(keepUndo: true);
        return;
      }
      await _study.answerPractice(
        current.card,
        rating,
        now,
        persist: practice.persist,
      );
      final refreshed = practice.persist
          ? await _study.contentById(current.card.id)
          : current;
      if (!mounted) return;
      final due = await _study.dueCounts(
        rootDeckId: widget.deckId,
        now: DateTime.now(),
      );
      if (!mounted) return;
      final rest = _queue.sublist(1);
      final next = refreshed ?? current;
      setState(() {
        _undoCard = current;
        _undoReady = practice.persist;
        _queue = repeat ? [...rest, next] : rest;
        _due = due;
        _revealed = false;
        _preview = null;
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

  Future<void> _undo() async {
    if (_busy) return;
    final practice = widget.practice;
    if (practice != null) {
      final card = _undoCard;
      if (!practice.persist || card == null) return;
      setState(() => _busy = true);
      final undone = await _study.undo();
      if (!mounted) return;
      if (!undone) {
        setState(() {
          _undoReady = false;
          _busy = false;
        });
        return;
      }
      final due = await _study.dueCounts(
        rootDeckId: widget.deckId,
        now: DateTime.now(),
      );
      if (!mounted) return;
      setState(() {
        _queue = [
          card,
          ..._queue.where((item) => item.card.id != card.card.id),
        ];
        _undoCard = null;
        _undoReady = false;
        _revealed = false;
        _preview = null;
        _due = due;
        _busy = false;
      });
      return;
    }
    setState(() => _busy = true);
    final undone = await _study.undo();
    if (!mounted) return;
    if (!undone) {
      setState(() => _busy = false);
      return;
    }
    _restoreRepeat();
    setState(() => _undoReady = false);
    await _reload();
  }

  void _restoreRepeat() {
    final undo = _repeatUndo;
    _repeatUndo = null;
    if (undo == null) return;
    if (repeatsInSession(undo.rating)) {
      if (!undo.wasRepeating) _repeatIds.remove(undo.cardId);
      return;
    }
    if (undo.wasRepeating) {
      _repeatIds.remove(undo.cardId);
      _repeatIds.insert(0, undo.cardId);
    }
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
      final due = _due;
      final blocked =
          widget.practice == null && due != null && due.dueToday > 0;
      final waiting = due?.dueToday ?? 0;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                blocked ? 'Limite du jour atteinte' : 'Session terminée',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.practice != null
                    ? 'Aucune carte ne correspond à cette révision.'
                    : blocked
                    ? 'Il reste $waiting carte${waiting > 1 ? 's' : ''} en attente. Le plafond du jour est atteint.'
                    : 'Rien à réviser pour le moment.',
                textAlign: TextAlign.center,
              ),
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
    final side = _revealed
        ? current.rendered.answer
        : current.rendered.question;
    final practice = widget.practice;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_queue.length} restante${_queue.length > 1 ? 's' : ''}',
                ),
                if (practice != null)
                  Text(practice.persist ? 'Révision ciblée' : 'Révision libre'),
              ],
            ),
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
        _gradeButton(
          'Encore',
          label(preview?.again),
          FsrsRating.again,
          Colors.red.shade700,
        ),
        _gradeButton(
          'Difficile',
          label(preview?.hard),
          FsrsRating.hard,
          Colors.orange.shade800,
        ),
        _gradeButton(
          'Bien',
          label(preview?.good),
          FsrsRating.good,
          Colors.green.shade700,
        ),
        _gradeButton(
          'Facile',
          label(preview?.easy),
          FsrsRating.easy,
          Colors.blue.shade700,
        ),
      ],
    );
  }

  Widget _gradeButton(
    String title,
    String interval,
    FsrsRating rating,
    Color color,
  ) {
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
              Text(interval, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RepeatUndo {
  const _RepeatUndo({
    required this.cardId,
    required this.wasRepeating,
    required this.rating,
  });

  final int cardId;
  final bool wasRepeating;
  final FsrsRating rating;
}
